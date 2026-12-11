# The choices — what the Lean now holds Softland to, as product statements

For Sid to read and judge. Written on 11 December 2026 by the session that
orchestrated RUN 2, after he asked for it:

> lean can code anything if we want to formalize a bad idea it will, it is on
> us to have the right choices that can be then formalised that is a very
> very very very important task

(Typed in that session; the record did not yet hold the line. Its id:
`memtool who "it is on us to have the right choices"`.)

**As of.** M1 at d4 (commit `80d40ff5`). While this page was being written,
the session that now carries RUN 2 judged the breaks that the search had
found on M1 and mended the design from d3 to d4
([findings/m1-breaks.md](findings/m1-breaks.md)). The entries below say d4
where that changed a choice. "This session" is the one that orchestrated
RUN 2 until the shutdown; "the carrying session" is the one after it.

**Brought to d5.** The carrying session then built d4, found it wanting
twice more (once by the search, once by argument), and mended it to d5
(commit `0bb48f32`): [m1.md](m1.md), "What changed from d4". It added the
lines marked **d5** below, at entries 4, 19, 21, 24, 28, 40, 41, 45 and 51,
and entries 54 to 57. Those lines are the carrying session's, and "I think"
in them is its own. [packets/B.md](packets/B.md) asks about thirteen of the
entries.

**What this page is.** Between your statements and the Lean, sessions made
choices: how to read a sentence of yours exactly, and what the mended design
(M1) does where your statements leave room. Lean proved or searched what it
was given; it did not judge any of these. Here each one is a sentence about
the product, in plain words, with whose it is and what I think of it.

**How to read an entry.**

- **Yours**: your words, or a position you said yes to (D1, D2, D3).
- **Follows**: nobody chose it, but I think what you said yes to forces it.
  The reason is given. That it is forced is my judgment: check it.
- **Chosen**: a session picked one way among several. It says which session,
  and the other way.
- **I think**: my own position, and how sure I am. Where I now think a pick
  was wrong, or that I let something pass that was yours to decide, it says
  so.
- The ids at the end are where it lives (a statement, a finding, a sentence
  of `Theory.lean`, a rule of [m1.md](m1.md)), so that a session knows what to
  derive again if you turn it.

"Owner" is your word; the forms say "holder". Reply with a number and a word
(yes, no, or how to turn it). Nothing here is agreed until you say so.

**If you read only eleven, read these:** 3, 5, 11, 13, 15, 16, 21, 28, 31,
35, 46.

## A. Who owns a layer

**1. Every layer has owners. An owner may do everything in it and is one
voice. Only a person is an owner.** An agent can do whatever an owner lends
it and can answer for the layer, but it is never an owner and never a voice.
- **Follows** from your yes to A4 and A5 with "on behalf of" (S32): if an
  agent were a voice, one owner and her agent would be two, and one person
  alone could remove another.
- **I think**: right. Sure. (S69, S32; `HoldersArePeople`, `HolderMayAll`)

**2. Each layer has a number, and it is never less than 2. It takes that many
owners to remove an owner, to let a new owner in and to lower the number.
(Closing takes every owner: 6.) One owner alone does everything else.**
- **Yours**: that removing takes a number of the layer (S44, A4).
- **Follows**: that it cannot be 1. With 1, one owner removes the other and
  then closes the layer alone, which is the history you judged wrong in A4
  (X102). And that letting in takes the number too: otherwise one owner lets
  in a friend and the two remove a third (X103).
- **I think**: the logic is right. Sure. What it means for people is 3.

**3. With one owner she does all of it alone. With exactly two owners,
neither can ever remove the other. From three on, any two can remove a
third.**
- **Follows** from 2. No way keeps your yes to A4 and lets one of two remove
  the other, except making the first owner special (5).
- So the walk "one maintainer's standing is ended by another" (W3, step 4)
  runs as: the owners end a maintainer who is *not* an owner. Someone who
  should be removable by one person is given every permission and is not
  made an owner.
- **I think**: it follows. Sure of that. Whether it is the product you want
  is the question for you. (X102; `EnoughCanEnd`, `NumberAtLeastTwo`)

**4. The voices are gathered over time.** An owner says "remove her" (or "let
him in", "the number is 3", "close") as an act on the layer's line, and the
deed happens at the act that brings the voices to the number. A voice counts
only while its sender is still an owner. It stands until the deed is done,
cannot be taken back, and is used up when the deed is done.
- **Chosen**: gathered over acts, by the maths side, since every act has one
  sender. Other way: one act signed by several.
- **Chosen**: no taking back, used once, by this session and the builder; the
  theory leaves both open. Other way: a voice can be withdrawn, or lapses.
- **I think**: gathering is right. Not being able to take a voice back is
  wrong: a "remove her" from months ago can be finished by one other owner
  today, and as the builder filled it in, the voice of an owner who was
  removed counts again if she is let back in. I would add taking it back.
  (X117; m1 rule 5, way 10)
- **d5**: a voice now ends with its sender's ownership, so it does not count
  again if she is let back in. Taking a voice back is still not there.

**5. The person a layer was made for is not special.** If she lets two others
in as owners, those two can remove her from her own layer. She keeps it by
not making others owners.
- **Chosen** by this session, leaning on your line of 26 November: who made a
  lane staying its one owner "is choice not a softland made fact". Other
  way: she can never be removed from her own layer.
- **I think**: fairly sure. (X116; m1 way 11)

**6. Closing a layer for good is an act of its own, and it takes every owner.
The base and the code can never be closed.** After it nobody owns the layer
or may change or give anything in it; whoever could see it still can; it
cannot be opened or made again.
- **Yours**: only on purpose, a choice a person can make, never the base
  (A4, A3).
- **Chosen**: every owner, by this session (the theory asks only the
  number). That seeing stays and that it is never made again: the maths side
  and the builder.
- **I think**: every owner is right. Fairly sure of the rest. (S72, S73, X106)

**7. A layer always keeps an owner who is a person: the last owner cannot
leave.** For the base: it always has someone inside who owns it.
- **Yours** for the base (A3). **Follows** for every layer, from "closed only
  on purpose".
- **Chosen** by the carrying session, after the search found a hole: the
  first owner let in a person who had never signed in, and left. Now only a
  person who has signed in can be let in as an owner, in every layer. Other
  way: that only for the base.
- **I think**: right. Sure. (S50, X125; m1 rules 5, 6, way 15)

## B. The base, `:system`, and what the software decides by

**8. At the first start whoever deploys names one person, and she owns the
base. `:system` owns nothing, is given nothing, answers for nothing, and
never changes what the base says.**
- **Yours**: someone inside holds the base; `:system` is only a name (A1, A2).
- **Follows**: that the first owner is named by whoever deploys. Someone must
  own the base in the very first state, and the record cannot name her.
- **Chosen** by the maths side: that `:system` never changes what the base
  says at all. It is stricter than S43's words. Other way: the software may
  write into the base under its name.
- **I think**: right. Sure. (S69, S71, S43, X110)

**9. Nothing is sent under `:system` from inside. A person sends her own
sign-in act.**
- **Chosen** by this session for M1. The store today sends her lane's first
  act under `:system` at her sign-in. Nothing a person can tell either way.
- **I think**: cleaner, fairly sure; the spec can go either way. (m1 way 8)

**10. Whoever is signed in and may change something of the base, even one
thing, answers for the base.** She is shown every ask put to it and may
reply.
- **Yours**: "the few people and agents who answer for the base" (A2).
- **Chosen** by the maths side: "even one thing". Other way: she answers only
  for her part, which needs parts (20).
- **I think**: unsure. Good enough for a first design. (X109)

**11. What the software decides by is a list fixed in the code, each thing
with a range of values. The values are kept in the base and changed from
inside; a new kind of thing needs new code.** In M1 one person who may change
that thing changes it alone.
- **Yours**: the software can be made to decide by what is added (A1).
- **Chosen**: "a value in a range the code knows" is the detail page's
  reading of your yes. That one person changes it alone is this session's.
  Other way: it takes the number of the base's owners.
- **I think**: the list and the range are right. On who changes it I now
  lean to the other way: it judges everyone and cannot be tried first (14).
  (S70, X105; m1 rule 2, way 6)

**12. Everyone reads what the software decides by as the base says it now.**
No layer can cover it with a value of its own or stay at an older point of
it.
- **Yours** (A6). **I think**: right. Sure. (S25; `DecidedByReachesAll`)

**13. But it judges the acts of another layer only from a point of the base's
line that the layer's own line names.** Anyone can move any layer up to a
newer point, nobody in the layer can stop it, and a point never goes back.
Until a layer is moved up it is still judged by the old value, though it
already reads the new one.
- **Chosen** by this session. Layers share no moment, so "reaches everyone at
  once" has no meaning for a verdict. The other way is one order for every
  layer's acts, and that gives up "everything is partitioned by the layer
  key" (F4), which you accepted.
- **Chosen** by the carrying session: that anyone can move a layer up, where
  the theory asks only that an owner of the base can. Asking "does she own
  the base now" would itself look at another layer's present. Other way:
  only an owner of the base, or of that layer.
- **I think**: it is the only way that keeps F4. Fairly sure. Of everything
  on this page it is the one I most want your eyes on. In practice the
  software would move layers up by itself. (X104; four sentences under S25;
  m1 rule 12, way 12)

**14. So a change to what the software decides by cannot be tried first, and
a first act cannot be judged by a new value at all.** A sign-in way works
only as something the software reads before it sends a person's first act.
- **Follows** from 12 and 13. **I think**: it follows. Sure. (X104, X105)

**15. The one such thing in the model is a bound on how many things one act
may say. A limit on how much a lane holds in all is left out.**
- **Chosen**: which thing, by the maths side; leaving totals out, by this
  session, because a total contradicts "as many lanes and tools as she
  wants" (S12). The store has totals.
- **I think**: S12 should read "within a limit that the base's owners can
  always raise". That is yours to say. (X71)

**16. A deploy never changes the verdict on any act that could be sent before
it, in any state. A changed rule needs a new kind of act.** And a deploy
takes away nothing that could be sent from inside.
- **Yours**: an old act keeps its answer (A7).
- **Chosen** by the maths side: "any act that could be sent, heard or not",
  which is stronger than "acts already on the record". It is the store's own
  means (S76, on trial). Other way: only acts already kept keep their
  answer.
- **I think**: unsure. The strong form is what makes "run again gives the
  same" safe, and it binds every future deploy. (S66; `KeepsOldAnswers`)

**17. Whoever deploys answers for the code, is shown the asks put to it, and
sends nothing from inside. Everyone may see the code layer.**
- **Chosen** by RUN 1's forms and, for seeing, by the builder. Whether
  whoever deploys is named on the record at each deploy is open (X28).
- **I think**: a placeholder until you say what whoever deploys is.

## C. Permissions

**18. What a layer says changes only by an act of someone who may change that
thing, judged by the state before the act.**
- **Yours** (S8, S24, F2). **I think**: right. Sure.

**19. A permission comes only from someone who has it. Nobody raises
herself.** After any act, whoever newly may do something got it from the
sender, who could already do it. Nothing can be given to oneself, or to
someone who already has it as an owner.
- **Yours** (S29, S31). The last sentence was **chosen** by the carrying
  session: without it two people could give each other the right to give,
  and the permission traced back to no one.
- **I think**: right. Sure. (`GivenByAHolder`; m1 rule 3)
- **d5**: when someone is made an owner, what she was given in that layer
  ends: as an owner she has everything there from nobody. What she gave from
  it stands, on her ownership. **Chosen** by the carrying session, after the
  maths side found a circle: the base's one owner held her seeing of it also
  from an agent, and the agent sees the base "from its owners". Other way:
  she keeps what she was given beside her ownership (55). (X139; m1 rule 5)

**20. A permission is to see, to change or to give, over one thing or over
every thing of a layer. There are no named parts yet.**
- **Yours**: a maintainer can be given a part only (S45).
- **Chosen**: one thing as the grain, by RUN 1's forms and M1. Your line of
  24 November has acts grouped at any time, into any number of groups.
- **I think**: right as a floor. Parts are owed. (X24)

**21. Every permission traces back, through people who each still have it, to
an owner. So when an owner is removed or leaves, or a permission is ended,
everything given from it ends in the same act.**
- **Yours**: it ties back to one person (S30).
- **Chosen**: "who each still have it", by RUN 1's form, kept; and that it
  falls with nothing taken over, by this session. Other ways: the chain only
  says who gave it, and what a removed owner gave stays (the store today);
  or those who remain take each one over ("re checked and presented or
  revoked", your line of 2 December).
- **I think**: it must not silently stay. Between "falls" and "is put before
  those who remain", unsure; I would offer taking over in the removing act.
  (X50, X108; m1 way 1)
- **d5**: a permission that was given also ends when its giver's right to
  give ends, not only when she loses the thing itself. **Chosen** by the
  carrying session. Other way: it stands while she still has the thing.
  (X139; m1 rule 3, way 18)

**22. One owner alone, the one who gave it, or the one who has it can end a
permission of someone who is not an owner.**
- **Chosen** by this session. Other way: it takes the number.
- **I think**: fairly sure. (m1 rule 4, way 4)

**23. An agent or a run has only what is lent. A person lends whatever she
may. Whoever may give can give, an agent too, if it was lent the right to
give. Lending is only to agents and runs: a person is given, never lent.**
- **Yours**: on behalf of, and at most what it was given (S32).
- **Chosen**: that an agent only borrows was on trial (S59) and M1 keeps it.
  That nothing is lent to a person follows in part: an owner who held
  something lent from another owner could never vote against her. That an
  agent can give was turned by the carrying session: at d3 an agent passed
  on only by lending, and one that had been lent the right to give could do
  nothing with it.
- **I think**: sure of the first sentence, fairly of the rest. (m1 rule 3)

**24. Nothing lent can be used against the one it is lent from.** A party
that has anything lent from her in a layer, directly or through others,
cannot by any act take away what she may do there, or her ownership.
- **Yours** (A5). Taken by the maths side at any distance, and for every act
  of the borrower, not only acts under that lend.
- **I think**: right. Sure. (S74; `LentNeverEndsItsSource`)
- **d5**: the search found a way round it at d4. An agent ended a permission
  of its own, and what it had given to someone it borrows from fell with it.
  Now an end is refused when anything that would fall with it belongs to a
  party the sender borrows from. (X138; m1 rule 4)

**25. What is lent ends when its lender ends it, or when her own permission
ends.** **Yours** for the first (the walk W4). The second **follows** from
21. Sure.

**26. A run does no more than it is lent.** **Yours** (S48). Sure.

## D. Layers and reading

**27. Everyone who is signed in, agents too, may see everything in the base,
always. In M1 someone who is not signed in sees it as well.**
- **Yours**: everyone has what is in it (S1).
- **Chosen**: agents too, by this session; on the store today an agent does
  not until it is lent. Not signed in: M1's pick; the theory says nothing of
  such a party. Your line of 7 October has them "roaming around on what is
  open".
- **I think**: fairly sure. (X45, X80)

**28. Anyone can sign in at any time and is then in. Nobody's yes is
needed.** Only a person signs in; an agent or a run is there from the first
start. Nothing is given to a person, and she is not let in as an owner or
able to make a layer, before she has signed in.
- **Chosen** by the maths side, and I let it pass. It decides a question
  that is yours: does anyone who signs in get in, or does it take someone's
  yes (X25). Other way: entering is judged by a sign-in way kept in the
  base, open or by invitation; that meets 14.
- **Chosen** by the carrying session: the second and third sentences. An act
  that gives to her or lets her in names her sign-in act, so that no verdict
  has to look at whether she is here now. Who may know that she has signed
  in is left open (X130, X132).
- **I think**: the first sentence I should have brought to you. Unsure.
  (S13; `CanAlwaysEnter`; m1 rule 1, way 16)
- **d5**: who is shown that she has signed in is 56. A person who has not
  signed in can still put a need to a layer (41).

**29. Signing in gives her a layer of her own. She is its only owner, nobody
else may do anything in it, and nobody else can start it.**
- **Yours** (S13). That nobody else can start it **follows** (X44). Sure.

**30. Her own layer rests on the base and follows it from the start. She can
make it stay at a point of the base, and follow again. While it stays,
changes to the base do not move what she reads.**
- **Yours** (A6). **Chosen**: a layer she makes later rests on the base and
  follows it too. Sure. (S75, X122)

**31. She can stay at any earlier point of a layer, not only where it now
ends. And whoever may see a layer now may read all it ever said.**
- **Chosen** by this session for M1. The theory asks only "where it now
  ends". Other way: only from the point where she was let in.
- **I think**: unsure. It means that letting someone in opens the past.
  (X73, X107, X111; m1 way 2)

**32. When her seeing of a layer ends, she keeps nothing of it.**
- **Chosen** by the maths side and M1. Other way: she keeps what it said
  when her seeing ended, so what she built on it still reads.
- **I think**: the safe default. Fairly sure. (X107; m1 way 3)

**33. In her own layer she can say a value at anything, which covers what
lies beneath, and can take it back, and then reads what lies beneath
again.**
- **Yours**: her own thing or the base's (S26). Taking it back **follows**:
  today, once she has written at a thing, the base's is covered for good
  (X52). Sure.

**34. She can always add one more thing to her own layer, and always make one
more layer.** Said "while she owns her own layer and it is not closed".
- **Yours** (S12). Sure, but see 15.

**35. A read looks through the layers that her own layer names, nearest
first, and no further.** Building on a layer brings what that layer itself
says, not what it was built on.
- **Chosen**: the store's way, kept by the maths side and by this session.
  Other way: the read walks on through what those layers rest on.
- **I think**: unsure. Your "fifty layers on top of each other" and "further
  taken by other users and built on top" read to me as the walking kind. I
  kept the flat one as the smallest floor, with a tool to write the list.
  (X14; m1 way 5)

**36. A layer beneath is read only where every owner of the reading layer
may see it.** **Chosen** by this session. Fairly sure. (m1)

**37. One user builds on another's layer only if that user lets her see it.**
- **Chosen** by the maths side. It answers part of X26. Fairly sure.
  (S36; `CanRestOnAnother`)

**38. A change to the base can be tried first.** A maintainer puts it in a
layer beside the base, those who want to try it rest on that layer, and
landing it is writing it into the base.
- **Yours**: it can be tried (S46, D3). As a layer beside the base:
  **chosen**. Sure. Not for what the software decides by (14).

**39. A person's thing becomes the base's when a maintainer writes the same
value into the base. No permission that was on her thing comes along.**
- **Yours**: it can become the base's (S27); nothing is left as a back door
  (S37).
- **Chosen**: as a copy only. Other ways: the layer is handed over; the base
  names the thing where it stays.
- **I think**: right as the first way. The others are owed. (X29, X121)

**40. Nothing in a layer is exposed to someone who may do nothing in it.**
Whatever others do there, everything she can find out stays the same: her
reads, what she is shown, the verdicts on her own acts.
- **Yours** (S34), narrowed by the maths side. Not said yet: a party who may
  see one thing of a layer and not another. Left out on purpose: what she
  was told (an ask, a reply, an act that names hers).
- **I think**: right as far as it goes. The case within one layer is owed,
  and waits on parts. (X124; `NothingExposed`)
- **d5**: the sentence was narrowed three more times, each because no design
  could hold it beside 2 and 7 or beside the road. Left out on purpose now:
  a history in which an act names an act that was never sent; what an ask
  or a reply that is heard tells (that the asker is there; that the replier
  answers for the layer); and the verdict on an act of hers that names an
  act she was never shown. The last is right only if, in the store, the id
  of an act cannot be guessed: that goes into the spec as something assumed.
  What it still forbids is on [findings/m1-breaks.md](findings/m1-breaks.md),
  X133. (X125, X130, X133)

## E. The road

**41. Whoever is signed in can put a need to any layer, whether she can see
it or not. Every ask is heard.**
- **Yours**: a way of communicating between (lane, group)s (S14).
- **Chosen** by the carrying session at d4. The maths side and this session
  had it the other way: only to a layer her own rests on or of which she
  sees something, so that she cannot find out that a hidden layer is there.
  That refusal looked at the other layer as it is now (51). Since every ask
  is heard, the verdict tells her nothing either way.
- **I think**: d4 is right, and I was wrong at d3. What is still open is
  what the owners of a layer she cannot see do with her ask. (X120, X131;
  m1 rule 9, way 13)
- **d5**: also from a person who has not signed in. At d4 her ask was
  refused, and a reply to it was heard all the same. (X136; m1 way 19)

**42. An ask is an act on the asker's own line. It changes nothing else
anywhere, and those who answer for the asked layer are shown it.**
- A session's statement that you accepted (S54, D3). "On the asker's line"
  was **chosen** by RUN 1. Sure.

**43. While someone answers for the asked layer, each of the three replies
can always be given: it is there; make it here, on this; it needs new
code.** A reply names its ask and carries no value. Its kind is the
replier's claim: nothing checks it, and a later reply may differ.
- **Yours**: the three kinds. The rest are sessions' statements that you
  accepted (S52, S55, D3) and X72. Sure.

**44. "It needs new code", from the base, takes two acts.** First an ask to
the code that names her ask, then the reply that names that ask.
- **Chosen** by the maths side. Fairly sure. (X112)

**45. An ask passed on names the one before it and never comes back to a
layer the chain has been through.** In M1 anyone whose road to the further
layer is open may pass on an ask that is on the record.
- The first is a session's statement that you accepted (S53). The second was
  filled in by the builder.
- **I think**: the second is too wide. I would let only those who answer for
  the asked layer pass an ask on.
- **d5**: since every ask is heard, anyone can pass an ask on. To let only
  those who answer for the asked layer do it would look at that layer as it
  is now (51), so it cannot be a verdict. It can be what a layer's owners do
  with what reaches them.

**46. Every act is kept on the line of the layer it was sent to, heard or
refused. A refused act changes nothing else. Its sender can raise any act of
hers to that layer, whether or not she can see the layer. The layer's owners
are not shown a refused act by itself.**
- **Yours**: kept, and can be raised (S33).
- **Chosen** by the maths side: raised by its sender only. Your line of
  12 October has "we can send like, hey, this user is trying to write
  this". Other way: shown to the owners by itself.
- **I think**: unsure. (X88; `CanRaiseOwnAct`)

**47. An act that is heard and names an ask is shown to the asker, with no
second ask. An ask is shown to whoever answers for the asked layer now.**
- Yours and accepted (S20, S56).
- **Chosen** by the carrying session: "now". One who no longer answers for a
  layer no longer sees the asks put to it. The forms had "what was shown
  stays shown". Other way: she keeps those she was shown.
- **I think**: fairly sure; it is 21 said of the road. (X126; m1 way 14)

**48. "Audited" means that asks, replies and refused acts stay on their lines
and stay shown to those they were shown to. Nobody else is given a way to
read them.**
- **Yours**: auditable. Narrowed by the forms.
- **I think**: who may read the trail is open, and yours. (X33, X119)

**49. An agent carries the road by being lent to, or by being let answer for
a layer by its owner.** **Yours** (S22), said as "can". Sure.

## F. What stays the same

**50. Each layer has one line, and it only grows.** F1. Sure.

**51. There is no order between layers, except where an act names another.**
So no verdict may look at what another layer says or allows now, only at
acts that it names. F4. Sure. This is what the search broke M1 on at d3: a
give that looked at whether the receiver had signed in, an ask that looked
at whether the asker sees the layer. At d4 it is one rule for every act.
At d5 an act names another by its id (54).

**52. Nobody has power by a name.** An id says its kind and no more. The few
that the code knows are `:system`, whoever deploys, and the first person.
F3, S39. That the first person is one of the few **follows** (X110).

**53. It can be said which point of the base judged an act: it is on the
layer's own line.** S49. Sure.

**54. Each act is sent once and has an id of its own. A second sending of
the same act is refused, kept on the line, and changes nothing. Two acts
that say the same are two acts.**
- **Follows** from how the store is: it refuses a repeat. **Chosen** for the
  model by the carrying session at d5, on the maths side's word. At d4 an
  act was what it says, so the same words sent twice were one act on a line
  twice, and "stay at the point after that act" could not tell them apart.
- **I think** (the carrying session): right. Sure. (X127, X137; m1, "Each act
  is sent once")

**55. An owner who is removed has nothing left in the layer, not even what
she was given before she was made an owner.**
- **Chosen** by the carrying session at d5 (see 19). Other way: she falls
  back to what she had before.
- **I think**: right as the floor; removed should mean out. Fairly sure.
  (X139; m1 way 17)

**56. Whoever gives something to a person, or makes her an owner, has to
name her sign-in act. In M1 that act is shown to nobody but her.**
- **Follows**: that it has to be named (28, 51). **Open**: who is shown it.
  The model lets anyone name it; in the store she has to have been shown it.
- **I think**: the base's owners are shown every sign-in, and she tells
  whoever else is to give to her. Unsure. (X132, X130; packet B, B8)

**57. An answer comes back one link at a time.** When a need was passed on,
a reply to the last layer is shown to whoever passed it on, and reaches the
first asker when that one replies to her.
- **Chosen** by RUN 1's forms, kept. Other way: it is shown at once to every
  asker above. Your line: "the replies and changes and all that should flow
  back up as well".
- **I think**: either fits your words. The other way costs one clause.
  (X144)

## G. Not in the model at all

Nothing below is decided by leaving it out. Each is a place where the model
is silent, so no proof says anything about it.

- Who may sign in, and a sign-in way as a gate (28, 14).
- A group as an owner, or as something to put a need to (X76).
- Named parts of a layer (20). A layer open to everyone, other than the base.
- A limit on a lane's total (15).
- Forgetting (your "forever never trim" stands; X10).
- Two deployments that merge (S41).
- Handing a whole layer over to the base (39).
- Who may read the trail (48). How a tool runs.
- Who is shown that a person has signed in (56).

## Where these came from

| | |
|---|---|
| Your statements and your yes | [3-statements.md](3-statements.md), [packets/A.md](packets/A.md), [packets/A-answers.md](packets/A-answers.md) |
| Each statement as a sentence | [4-forms.md](4-forms.md), `proofs/Softland/Theory.lean` |
| What the forms found | [findings/run-2.md](findings/run-2.md), [findings/read-back-2.md](findings/read-back-2.md) |
| The mended design and the ways it did not take | [m1.md](m1.md), [joint-check.md](joint-check.md) |
| What the builder filled in | [6-m1-against-the-theory.md](6-m1-against-the-theory.md), "Filled in" |
| Your own lines on the open questions | [sources-open-questions.md](sources-open-questions.md) |

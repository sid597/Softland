# Softland — Laws of Waist 1

Written 14 December 2026, from the session in which Sid answered the Waist 1
questions (13–14 December). Changed the same day in a second pass: two Lean
sessions tested the 51 laws for contradictions, and Sid went through what they
found. Changed on 15 December in a third pass: five sessions had read one
machine out of these laws ([MACHINE.md](MACHINE.md)), what it needed from Sid
was put to him ([PASS-3.md](archive-2026-12-20:history/proofs-2026-12/PASS-3.md)) with the four Path-2 calls that were
still open, and he answered fifteen questions; four more lines (P1, P4, P8 and
P13) were stated to him, and he answered them by not stopping them. Changed
again on 15 December in a fourth pass, from his answers at a second sitting
([sitting-2.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/sitting-2.md)),
which sorted every point that run 2 left for him into fifteen questions.
Changed once more on 15 December in a fifth pass, from his replies to the
two points that run 3 left for him
([replies-after-run-3.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/replies-after-run-3.md)).
Changed on 16 December in a sixth pass, from his answers at a third sitting
([sitting-3-answers.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-5/sitting-3-answers.md)),
on the stored form before the first kept act.
Waist 1 is what the compiled code holds whatever any data says. Waist 2, what the base holds on day one as data, is not
on this page: Sid deferred it on 14 December.

**What is his and what is a session's.** Every wording is a session's. The tag
on each law names what stands behind it:

- an **S** or **F** number is a statement he approved on 11 December
  ([pages/3-statements.md](archive-2026-12-20:proofs/pages/3-statements.md));
- **lock n** is one of his eleven decisions of 13–14 December, listed at the
  end;
- **call n** is one of his eight choices in the second pass, listed at the end
  with his words;
- **list** is a line of the second pass that was put to him with no choice to
  make, in one list. He approved the list whole. These lines are his to turn;
- **answer n** is one of his fifteen answers in the third pass, listed at
  the end with his words;
- **list 3** is a line of the third pass's list. He approved that list whole,
  as it was sorted for him. These lines are his to turn;
- **stated** is a line of the third pass that was put to him with no choice to
  make, as forced by other laws or as a default. He stopped none. These lines
  are his to turn;
- **Nov n** is entry n of his decisions of 26–28 November
  ([archive-2026-12-20:src-store/README.md](archive-2026-12-20:src-store/README.md)), which the first writing
  of this page had shortened;
- **FP** is one of nine lines of the first writing's final pass. He said "yes
  to all" to them on 14 December and said that he did not look them over.
  Section L says where each stands now;
- **Q n** is his answer to question n of the second sitting (15 December),
  listed at the end with his words;
- **R n** is his reply n after run 3 (15 December), listed at the end with
  his words;
- **3rd** is his third sitting (16 December). **3rd A**, **3rd B** and
  **3rd C** are his three answers there. **3rd line n** is one of seven
  lines that were put to him with no choice to make, as forced or as a
  default; he let each stand, and each is his to turn. The end of this page
  lists them with his words;
- **forced** is a line of the fourth, fifth or sixth pass that other laws or
  his answers leave one way. A session wrote it, and it is his to stop. The
  end of this page lists them.

**Numbers.** A law keeps the number it had in the first writing. Law 10 is
removed and its number is not reused. Law 52 was added in the second pass and
sits in section D. Laws 53 to 58 were added in the third pass and sit in
sections B, D, F, G and J. Laws 59 and 60 were added in the fourth pass and
sit in sections B and F. The fifth and sixth passes added no law.

Nothing here is built. Section L says what is not proved and what is not
verified.

## A. The record

1. A line only grows. An act in a line is never erased, and an undo is a new
   act. What can be erased sits beside the lines (I). *(F1)*
2. Every act is judged once, by the state before it, and is kept whether taken
   or refused. A refused act changes nothing. *(F2, S33)*
3. Lanes have no order between them. A verdict reads only its own lane's past,
   the base's policy at the point the act is judged at (law 7) and, for a
   person who signs or is named on the fixed path, her sign-in standing, her
   keys and any right to make lanes, as the base holds them at that point
   (laws 16, 32, 55); for an agent, whose agent it is, as the base holds that
   fact at that point (law 60); and, for an agent in a lane it made while the
   lane is a draft, its lend in the base (law 55).
   *(F4, lock 2, list, list 3, answer 6, Q6, R3)*
4. A second run of the gates over the depots gives the same tables.
   *(13 Oct, lock 2)*

## B. Judging

5. Before the depot, the door stamps five things on an act: the act id, the
   time, the rules edition, the base point, and the sign-in outcome (law 31).
   It stamps only a base point that exists. The maker's `:version` names only
   the act's list of fields; until an act is kept for good, that list is
   number 1, made again. The act id is law 54's.
   *(lock 2, list, stated, Q8, Q11)*
6. An old act keeps its answer when the code changes. Every shipped rules
   edition stays runnable. *(S66, lock 2)*
7. Each part keeps the newest base point and rules edition it has judged by,
   and never judges below them: an act is judged at the later of its own
   stamps and what its part has reached. The fixed path keeps its own. Only a
   taken act moves them. In the base, an act is judged at its own position in
   the base's line. A base point counts the base's taken acts that changed
   its policy or a person's record. *(FP3, list, list 3, Q11)*
8. Anything from outside that a verdict needs, such as the time or a
   provider's keys, enters as a fact sealed into a line. No verdict reads
   anything outside a line. *(locks 2, 9)*
9. The base's policy reaches every lane, and a lane can lift none of it. The
   policy holds the base's rules and numbers, as data, and does not grow with
   the number of people. Today these are its sign-in ways, caps and global
   rules, the longest chain of lends (law 44), who may make a lane and the
   pace of making lanes (law 55), the distances of law 58, the numbers under
   the code's ceilings (law 49) and the rule on adding a key (law 56). A
   global rule judges rows only, and looks only at the act.
   *(S25, lock 7, list, stated, Q8, Q16)*
10. *Removed in the second pass.* It said that a base change that widens what
    is accepted cannot be tried first on a live lane. Laws 9 and 13 already
    say so: the base's policy reaches every lane, and a lane's own rules can
    only refuse more. A change is tried in a draft lane. *(FP4, list)*

Added in the third pass:

54. An act's id is made from its sender and a value she picks; for a stored
    reaction the value comes from its cause (law 42). The gate checks the
    sender's half, so nobody else can use her ids. An id is used once in a
    line: the same act arriving again under it is answered and not judged
    again, and another thing under it gets a word and changes nothing. The
    digest of what was sent is kept beside the id. The id is opaque: it shows
    no position in the lane and no sender. It is 16 bytes: one hash of the
    sender, the lane and the value she picks. Her pick rides beside it on the
    record, and the lane is not written inside it. The digest covers what she
    sent, without the door's stamps. A lane's id is made the same way: one
    16-byte hash of its maker and a value she picks (law 55). So is an
    agent's: one 16-byte hash of its person and a value she picks (law 60).
    Each item that an act starts (a permission, a hold, a voice and the like)
    has an id of its own: one 16-byte hash of the act's id and the item's
    index in the act, never the two written side by side. It is opaque as the
    act's id is, and the same act sent again gives the same ids.
    *(answer 8, 7 Oct, list 3, Q9, Q16, R1, R2)*

Added in the fourth pass:

59. An act names the ids of what it stands on: the permission or hand it
    uses, her ownership, the owner state it was written against, and the
    voices it counts. A verdict reads her standing from those ids and nowhere
    else, and refuses an act that names a right she does not hold, or none
    where it needs one. An act that names an item that is not hers is refused
    in the same words as one that names an item that is not there, so a
    refusal never says that another's item exists. A row is never something
    an act stands on. Her tool fills the ids in, and which right to use is
    hers or her tool's to pick.
    *(Q1, forced, R2)*

## C. Stored code

11. The core holds one small interpreter with a fixed set of operations. Each
    has a bounded cost in steps and bytes, and none does I/O. An edition's
    operations keep their meaning and cost for good. *(lock 1)*
12. The interpreter runs lane rules and index folds in the gate, sign-in
    verifiers at the door, and stored reactions in the core's runner.
    *(locks 1, 6, 10)*
13. A stored rule can only refuse, and it judges only ordinary writes into its
    own part. A rule reads its part only through what the act's sender may
    see: an act on which it reads outside that is refused, and on every other
    act it runs for every sender. A rule that looks only at the act runs for
    every sender. No rule reads an index.
    *(FP1, locks 3, 7, call 4, list, answer 13)*
14. An index fold never refuses or delays a write: a write never waits for a
    fold and never fails because of one. A fold that fails marks only its own
    index stale. Folds are per part. *(FP2, lock 7, list)*
15. The gate makes no calls out. A call out is an intent on a line; a worker
    outside performs it and writes the result back as an act. *(locks 1, 2)*

## D. Owners — the fixed path

16. Only a person is an owner. She must have signed in first; the base's first
    owner, named at deploy (law 23), is the one exception: she adds her first
    key and is seated at deploy, before the base holds a sign-in way. In the
    base, and in a lane that has opted in to signatures, she must hold a key
    when she is seated. *(FP5, lock 6, list, Q14, 3rd B)*
17. Each owner's voice has a weight of at least 1, and each lane has a number
    T of at least 1. Two acts pass only when the voices behind them reach T:
    *(lock 3, call 1)*
    - the **owner act**, which states the whole change at once: each ownership
      it keeps, ends or starts, by its id (law 26), each weight, T, the
      silence timer's setting (off, or on with its set time), and whether
      signatures are on. It names the owner
      state it was written against, and is refused if that state has changed
      since. A challenge or an "I am here" (law 21) does not change that
      state;
    - the **close**, which closes the lane for good.

    The **fixed path** is these two acts, the voices on every act that takes
    T (law 53), the making of the lane (law 55), and the challenge and "I am
    here" of law 21. Where the other acts that take T sit is not decided
    (section L). *(answer 1)*

    The **owner state** holds the seats, T, the silence timer's setting,
    whether signatures are on, how voices are counted (today's value: weights
    against T), law 53's three voice defaults and what stops a challenged
    owner's clock (law 21), each as a value. *(Q11, Q16)*
18. An owner act is judged by the state it leaves, in every lane alike:
    *(lock 3, S73, call 2)*
    - the owners left can reach T;
    - with two or more owners, none reaches T alone.

    Whether one owner's voice is needed for every change is the owners' own
    choice of weights and T. The code holds no rule on it, for the base or for
    any other lane.

    Owners are counted by person, and a person holds one ownership in a lane
    at a time. *(list 3)*
19. A lane limit applies only to ordinary writes into parts and to the giving
    of permissions, and a stored rule only to ordinary writes into its own
    part (law 13). Neither applies to anything else: the fixed path, an act
    that only takes away (the ending of a permission, the erasing of bytes or
    of a vault entry, the revoking of a key), or the setting and lifting of
    rules, limits and settings, the base's global rules among them. The
    making of a lane is judged by the base's policy (law 55); nothing else on
    a fixed path is. Where this page says that nothing can refuse an act, it
    means no limit, stored rule or close: the code's ceilings (law 49), the
    sign-in check and, where signatures are on, the signature check still
    apply. *(lock 3, list, list 3, answer 6)*
20. Closing takes T. A closed lane stays readable, and still takes acts that
    only take away: the ending or the narrowing of a permission and the
    erasing of bytes beside the line, with the voices that an erase by T
    needs (law 47). Removal by silence (law 21) still works in it, and its
    owners may still switch the silence timer on, by T; nothing else changes
    its owners. A closed lane takes any voice: a voice by itself changes
    nothing, and the act it is for is what is judged when it lands. The base
    never closes. *(lock 3, S72, S50, call 8, answer 12, Q15, 3rd line 6,
    forced)*
21. By T, a lane's owners may switch on a silence timer with a set time. It is
    off by default. *(lock 4, FP6, call 3, list, answer 2, list 3, stated)*
    - Any one owner may challenge another. Nobody else may. A challenge
      against an owner already challenged changes nothing.
    - Any taken act of hers on the fixed path stops the clock: an "I am
      here", which nothing can refuse while she is an owner, a voice of hers,
      a challenge, an owner act or a close that she sends, or the taking back
      of a voice of hers. This is the default of a setting of the owner state
      (law 17). *(Q4)*
    - An owner may send an "I am here" whether the timer is on or off. Where
      signatures are on, an "I am here" and a challenge are signed (law 32).
    - Once her time has run out, an owner act may remove her, and any other
      owner whose time has run out, without their voices. It needs the lower
      of T and the weight of the owners who remain. T becomes that same
      number, and it changes nothing else: no weight, no other ownership, no
      setting.
    - The fixed path's clock only moves forward, by taken acts. A challenge
      starts at the later of that clock and its own door stamp, and a removal
      counts the later of the two as now. Her time runs out only when the set
      time, plus the two distances by which law 58 lets a door's time stand
      behind and ahead, has passed. *(Q16)*
22. A change to the base's policy (law 9) takes T, in the code, unless by T
    the base's owners handed that piece to someone. A hand is a permission on
    that piece, given by T. It is ended by its holder or, by default, by any
    one of the base's owners (law 52); law 28 does not reach it (law 56).
    *(lock 3, S45, answer 4, Q3, Q16)*
23. Whoever deploys names the base's first owner, with her key. She sends the
    base's first acts herself, at deploy: her first key, unsigned as any
    first key is (law 32), and then her seat and the base's first owner
    state, signed with that key. Until the base's policy first holds a sign-in
    way, her acts in the base carry a sign-in outcome that names the deploy
    in place of a sign-in way (law 31). The gate takes that outcome only in
    the base, only from the base's first owner, and only until its policy has
    ever held a sign-in way: once one is added, the deploy's outcome is
    refused for good. `:system` owns nothing and
    holds nothing; it is only the name the software writes under, and it
    never writes a fact into a part. *(FP9, S71, list, 3rd B)*

Added in the second pass:

52. The owner act, the close, a change to the base's policy, the handing of
    a piece of it (law 22) and the revoking of another's key (law 56) take T,
    in the code. For every other owner power this list is the default, with
    no rule behind it, and a number for each power stays open as data
    (section L). *(call 7, Nov 6, 7 Dec, list 3, answer 4, Q3)*
    - By default one owner alone can write the lane's settings and limits,
      set and lift stored rules, end an ordinary permission, end a hand of a
      piece of the base's policy, and give a permission. Giving see is among
      them, though what was seen cannot be taken back.
    - By default these take T: erasing another's bytes (law 47) or another's
      entry in the email vault (law 48).

Added in the third pass:

53. Every act that takes T passes in one way. *(answer 1, stated)*
    - A voice is an act of its own, by one owner. It lands before the act it
      is for, and says what she agrees to: which act, with what content.
      Inside that content an act's own items are named by their place in the
      act, so the content holds neither its sender nor her pick. An act is
      judged once (law 2), so it cannot wait for voices. *(3rd line 4)*
    - The act itself lands after. It is taken only if the live voices that
      name it reach T, or the lower number of law 21 for a removal by
      silence.
    - A voice is signed wherever signatures are on (law 32).
    - A voice is kept with the owner state it was given under, apart from
      what it agrees to.
    - A voice is used up by the one act it lets through, whoever sends that
      act: once that act is taken, the voice counts for nothing more. *(Q13)*
    - Three defaults, each a value in the owner state (law 17): a voice is
      dead once the owner state it was given under is replaced; its owner can
      take it back before the act lands; it cannot be lent. A dead voice is
      kept, not refused: it counts for nothing, and as a taken act of hers it
      still stops her clock (law 21). *(Q16, forced)*
55. Who may make a lane is the base's policy, as data. By default any person
    who has signed in may. The base's owners can narrow it to persons who
    hold a right given in the base. *(answer 6, 2 Dec, stated)*
    - A lane is born with one owner: the person who made it, or the person
      whose agent made it.
    - Its id is made like an act's: one 16-byte hash of its maker and a value
      she picks (law 54), so nobody else can make it first. *(Q16)*
    - The making act may also say the lane's settings. It lends nothing. A
      lane that an agent makes is a draft: while it is a draft, the agent
      stands in it on its lend in the base (law 3), and that standing ends
      when the lend ends or the draft is taken over. For now a draft is never
      taken over. *(Q6, Q8)*
    - No count of lanes per person is part of a verdict (law 3). The door
      paces the making of lanes (law 49), by a number in the base's policy.

## E. Permissions

24. A permission comes only from someone who holds it. Nobody raises her own
    standing. Passing a right to another person needs the right to give it,
    which a permission carries or not; lending what one holds to one's own
    agent or run (law 60) comes with holding it. The right to give reaches
    named parties. Giving to everyone is apart from it: until a permission
    can carry that, only an owner gives to everyone.
    *(S29, S31, Nov 3, Q5, 3rd line 7)*
25. What is lent only narrows, is capped by what its lenders hold now, and
    falls when a lender ends. Agents, runs and stored reactions only borrow.
    What a borrower passes on is lent from her borrow. Nothing lent can end
    what it was lent from. *(S32, S59, S74, Nov 4)*
26. A give to a person stands on its own unless it was lent. The gate never
    ends it because its giver ended. Every permission, an ownership among
    them, has its own id (made as law 54 says), and keeps the name of who
    gave it and the id of the permission it was given from and, when it is
    lent, the id of the permission it is lent from. Ended is ended: giving again is a new
    permission with a new id, and nothing lent from the old one comes back.
    Narrowing is not ending: a narrowed permission keeps its id, and what was
    lent from it stays, capped to what is left (law 25).
    *(lock 5, Nov 1, 4 and 6, list 3, Q11, R2)*
27. Removing an owner ends her ownership only: what she lent from it falls,
    what she gave stands, and any other permission she holds stays until it is
    ended. *(FP7, Nov 4)*
28. An owner sees and writes on every part of her lane, can give on every
    part of it (one owner alone, by default: law 52), and sees every
    permission in it. A permission can be ended by its holder, by its
    giver while the permission she gave it from still stands, by a lender
    above it and, if it is an ordinary one, by any one owner. The same four
    can see it. An ownership is ended only by an owner act.
    *(Nov 5, 7 Dec, lock 5, call 6, list 3, Q3)*
29. See and write are separate rights, per part. What a permission covers is
    one value: a part by default, and one exact act is one value of it.
    *(lock 7, Q11)*

## F. Identity

30. A sign-in way is stored code in the base, run at the door. It establishes
    who you are as of the point the act is judged at (law 7). Revoking it
    stops sign-ins through it from that point on. It ends no ownership and no
    permission by itself; those are ended by acts of their own.
    *(lock 6, list, list 3)*
31. A provider's token or an email never enters a line. Only the outcome does:
    the id of who signed in, which verifier, base point. An act sent at
    deploy names the deploy in place of a verifier (law 23).
    *(lock 6, 3rd B, forced)*
32. A key signature, checked by fixed code, is required for every act on the
    fixed path (a voice, an "I am here" and a challenge among them) in the
    base, and in lanes that opt in, which takes T (law 17), and for every act
    on a person's keys, her first key apart (law 56). Every other act is
    unsigned. Where signatures are on, the signature rides beside the act on
    the record, as the door's stamps do, and says which key; it signs the
    act's digest (law 54). The scheme is a value of the key, and the first
    edition ships one scheme. The base is the only authority on a person's key:
    the gate checks a signature against the key the base holds at the point
    the act is judged at (law 7), never on a door's word, and a key revoked
    in the base stops working in every lane.
    *(lock 6, call 7, list, answers 1 and 2, list 3, Q2, Q10)*
33. Keys belong to a person, and weight belongs to the owner. Several keys are
    one voice. *(lock 6)*

Added in the third pass:

56. The base's policy (law 9) and each person's keys are kinds of their own
    and not parts, so law 28 does not reach them. *(answer 4, stated)*
    - Only a person adds a key for herself. What more that takes is a rule of
      the base, as data. Until stored rules run, the code's default is: her
      first key by signing in (the base's first owner's at deploy, law 23),
      and any further key signed by a key she already has. A person who holds no key may add a new first key once the
      base's owners allow it, by T; a key she set aside in advance needs
      nobody. *(Q14, 3rd B)*
    - A key is revoked by its person, or by the base's owners by T.

Added in the fourth pass:

60. Whose agent an agent is is a fact of the base that only that person
    sets, as only she adds a key for herself (law 56), and it stands apart
    from anything she lends the agent. "One's own agent" (law 24), "a
    person's agents" (law 43) and "the person whose agent made it" (law 55)
    read that fact. Until it is kept for an agent, a lend to that agent is a
    lend to someone else's agent. *(Q5)*
    - An agent's id is made like a lane's: one 16-byte hash of its person and
      a value she picks (law 54). So an agent is one person's by its id: the
      gate checks the id against the person who records the fact, and a
      record under an id not made from her is refused. Nobody records
      another person's agent as hers, and nobody takes an id before her.
      *(R1, forced)*
    - An agent here is one instance, the party that acts under one id. What
      several agents are made from, a shared blueprint, is ordinary data in
      Softland and not a party. *(R1)*
    - An agent that serves several persons is its maker's. Others lend to it
      as to someone else's agent, where law 24 lets them. *(R1)*

## G. Parts and reading

34. A fact sits at `[lane part entity key]`. The lane is the one order, and a
    part is the unit of audience. *(lock 7)*
35. A part is read whole. Whoever may see it reads all it ever said, and
    readers with the same clearance see the same thing. *(lock 7)*
36. Every lane-wide number is per part or hidden: stamps, base points, counts,
    limits, reverse indexes, refusal receipts. Every control that a lane's
    verdict reads is in the owner state or belongs to one part; the base's
    policy and a person's keys are places of their own (laws 56, 57). What judges a writer
    is hers to learn, whether she sees the part or not: its limits, its rules
    that look only at the act, and the point she was judged at.
    *(lock 7, list, list 3, answer 10, stated, Q2)*
37. The store serves a part only to those who may see it, at every hop of a
    read through layers and at any past point. A read of a past point needs
    see now (law 35). Layers are put together at read; a verdict never reads
    through them. A holder can still retell what she read.
    *(S34, S55, list, list 3)*
38. A fact row has three states: value, hide, inherit. Hide and inherit are
    said by a slot of their own, never by a missing value. *(lock 8, Q11)*
39. `:replaces` is optional, names one row of its cell and needs see. Whether
    a write with it is refused as stale is a rule of its part, as data. The
    default: it is refused unless the row it names is the latest of its cell,
    and once taken it supersedes every earlier row of that cell. The code
    holds this default only until stored rules run. Without `:replaces`, both
    writes are kept and the conflict is raised, to the part's readers only;
    which one shows as newest is worked out at read, as a default that can
    change. `:based-on` is kept on every act, and a read can give it
    back. It is a map from an id to a whole number and holds nothing else;
    what an id names and what a number counts is the tool's. The code checks
    that form and holds it against nothing, and a part's rule may read it.
    *(lock 10, 27 Nov, 13 Oct, list, answer 3, list 3, 3rd line 2)*
40. A refused act is read by its sender, the lane's owners and, for an
    agent's act, the person whose agent it is (law 60), and by nobody else.
    Her receipt shows no hidden count, and she can raise it.
    *(lock 11, S33, Q8, Q12)*

Added in the third pass:

57. An act has one place: one part of its lane or the lane's fixed path,
    and in the base also the base's policy or one person's record, which
    holds her keys (law 56), whose agents are hers (law 60) and her right to
    make lanes (law 55). Each is judged at its own place.
    *(answer 5, Q2, forced)*

## H. Reactions

41. Reactions run outside, as any party with a lent permission, and inside,
    where the core runs a stored reaction when an act lands. *(lock 10)*
42. A stored reaction is a party that someone installed and lent to, and it
    falls with its lender. The core stamps the cause on each act it sends,
    and the act's id comes from that cause (law 54), so a second run does not
    fire it twice. A person's own acts carry no cause part.
    *(lock 10, 2 Dec, list 3)*
43. One count applies to every party, whether a person, an outside agent or a
    stored reaction. What a person's agents, runs and stored reactions do
    counts against her, per part, and she answers for it. For an agent she is
    the person whose agent it is (law 60), not the person at the root of a
    lend it uses; for a run or a stored reaction, the person at the root of
    its lend. A lender learns nothing of a borrower's writes in a part she
    cannot see. Finer counts stay open (section L).
    *(lock 10, list, list 3, Q12; not built today)*
44. A chain of causes has a maximum length, and no shared pool exists that one
    party can drain for the others. A chain of lends has a maximum length
    too: its number is data in the base's policy, under a ceiling in the
    code. *(lock 10, list 3)*
45. Stored code run by the core writes only into the part it read, and only
    inside its lane. Writing to another part or out to the network needs a
    release from a person who may see the source; a write into another lane
    goes as an intent that a worker with a right there performs (law 15). The release is lent, and ends when the see
    it was lent from ends. A person is never held back by this.
    *(lock 10, list, list 3, forced: Q7)*

## I. Beside the lines

46. A writer may put bytes beside the line and write only their digest into
    the line. Reading the bytes needs see on the fact that names them. A hold
    on bytes is per part and is made only by uploading them: naming a digest
    gives nothing. The digest is salted, so that once the bytes are gone it
    cannot confirm a guess. No verdict reads the bytes. Bytes uploaded for a
    refused act start no hold; the door may keep them for a set time, for a
    resend by the same sender, and the time is data.
    *(lock 9, list, list 3)*
47. The writer can erase her own bytes, and the lane's owners can erase
    anyone's by T (law 52). The writer of bytes that an agent uploaded is the
    person whose agent it is (law 60); of bytes that a run uploaded, the
    person at the root of its lend. The digest stays. Erasing one hold never
    removes another, in another part or in another lane.
    *(lock 9, call 7, list 3, 3rd A)*
48. Two stores can erase: this one and the email vault. Nothing else can. A
    person erases her own entry in the vault, and the base's owners can erase
    another's by T. *(locks 6, 9, call 7)*

## J. Limits

49. The code holds ceilings on one act and one turn. The door turns a flood
    away before the depot, and what it turns away is not an act. The ceilings
    on one act are set so that the door's work on one thing is about a tenth
    of a second. A ceiling is raised by a new release of the code, and is
    never lowered while an edition that took more is read.
    *(as built, lock 9, list, 3rd line 3)*
50. Any one owner sets the lane's limits, under a cap from the base's policy
    (law 52). The limit in force is the lower of the lane's limit and the
    base's cap at the point the act is judged at. A setting above the cap is
    kept and not refused. *(FP8, call 7, list 3)*
51. The code holds no lifetime total for a lane. *(lock 9, S12)*

Added in the third pass:

58. The laws assume four things of a door. *(answers 14 and 15, Q8)*
    - Only a door appends to a depot.
    - The time a door stamps is within a set distance of the time the act
      reaches the depot, behind as well as ahead.
    - The base point a door stamps is at most a set distance behind.
    - The door's pacing always leaves each person room for acts that only
      take away and for an "I am here".

    The distances are data.

## K. Older rulings

**Stand:**

- 13 Oct: a second run gives the same tables.
- 26–28 Nov: a give stands unless lent; every permission has its own id;
  passing to a person needs the right to give; four parties may end a
  permission (entries 1, 3, 4 and 5).
- 27 Nov: two writes to one place are both kept, and the conflict is raised
  ([proposal/OPEN-FOR-SID.md](../proposal/OPEN-FOR-SID.md), C3).
- 2 Dec: a run is the who, a person's act carries no `:because-of`, and logs
  are kept for good.
- 7 Dec: "any owner and owner is who has all the permissions access". By
  call 6 it reaches every part of her lane.
- 14 Oct: order never uses time.
- 19 Nov: no signatures, outside law 32.
- 9 Oct: a person's id is opaque and her sign-in links can be erased.
- 7 Oct: the two speed classes.
- 7 Oct, 13 Oct and 28 Nov: two depots and two gates, and a lane's speed as
  its own choice (answer 10).
- 7 Oct: a repeat is answered, not decided twice (law 54).
- 13 Oct: how a conflict is handled is for the layer, the group or the tool;
  the store gives a range and a default (law 39).
- 2 Dec: an agent may make lanes for its person, and the making act may say
  the lane's settings; a lane an agent makes is a draft, and for now a draft
  is never taken over (law 55, Q8).
- 20–21 and 26–28 Nov: a permission for one exact act, and everyone as a
  holder (Q11).
- 26–28 Nov (entry 3): inviting named people is apart from publishing to
  everyone, his option b (law 24, 3rd line 7).
- 6 Oct (entries 11 and 12): `:based-on` is a map from a fact id to a carried
  stamp, a whole number. The sixth pass reads the key as any id, and the
  number as whatever its tool counts (law 39, 3rd line 2).
- 13 Oct (entry 4): a copy of the base's rows on every task, for those who
  read the base. It is built after the first build (3rd C2).

**Retired:**

- 8 Dec: only `:system` writes limits.
- 28 Nov: one owner may end another.
- `:system` owns the base.
- The 2 Dec freeze, once the rules-edition stamp is built.

**Changed:**

- 13 Oct: the base's copy on every task becomes the policy and each person's
  standing and keys, kept by base point (answer 11). The second pass had made
  it the policy part only. A person's standing and keys are held once on each
  task, not once in each lane.
- Lock 10's refusal of a stale write becomes a rule of the part, with that
  refusal as its default (answer 3).
- Call 4's letter is turned: a rule that reads its part no longer refuses
  every sender who cannot see it, only an act on which it reads outside what
  she may see (answer 13).
- Call 8's closed lane also takes removal by silence (answer 12).
- Law 52's reason, "what another owner can undo", is dropped. Its list stands
  as the default (list 3).
- Law 21: any taken act of hers on the fixed path stops a challenged
  owner's clock, as P4 was stated to him (Q4). The line written here in the
  third pass, "an 'I am here' or any voice of hers (stated)", was not what
  was stated (Q16).
- 7 Oct: each lane holding its own copy of what its gate reads gives way to
  answer 11: each task holds the base's policy and each person's standing
  and keys, by base point (Q8).
- 2 Dec: the making act's lend to the agent that asked gives way to the
  agent's lend in the base (law 55, Q6).
- Law 43: an agent's acts count against the person whose agent it is, not
  the person at the root of the lend (Q12).
- Law 47: the writer of bytes that an agent uploaded is the person whose
  agent it is, not the person at the root of its lend (3rd A).
- Law 39's "points inside the part" is dropped: the code never checked it
  (3rd line 2).
- F1 gains two erasable stores beside the lines.
- S46 stands as it was: law 10, which narrowed it, is removed.
- Lock 3's five acts are one owner act and the close (call 1).
- Lock 3's third after-state rule, and S44 as something the code must hold,
  are turned (call 2). Whether an owner can be removed by the rest is the
  owners' choice of weights and T.
- S72's reading of "closed for good", which was a session's, gives way to
  law 20 (call 8).

## L. Not on this page

- **Waist 2.**
- **Inside the Path-2 calls, which are answered** (answers 8 to 11,
  [../NOW.md](archive-2026-12-20:NOW.md)):
  - the number of tasks: 32, as a setting of the launch (3rd C1). Rama cannot
    change it after launch; the road to another number is a second run into
    a new module;
  - how a lane changes its speed after it is made (28 Nov, not built);
  - a root in the policy with a proof on the act, in place of each task
    holding the people's standing and keys, as a later edition.
- **Chosen when the interpreters are merged:** the exact operations, and the
  mechanisms for laws 43 and 44.
- **Parked in the second pass, not decided:**
  - different kinds of seat that vote on different things, such as "founders
    and investors must each agree". One T cannot say it;
  - a number for each owner power. Law 52 holds the default list;
  - a stored rule that reads only its sender's own earlier acts, which would
    refuse a second vote at write;
  - the distances of law 58. No number is chosen. Until every door has heard
    of a base change, an act through a slow door is judged by the older
    rules (Q8);
  - what the owner tool shows before a voice is given: who could then block
    every change, and what a new owner will be able to read;
  - whether starting an ownership needs the new owner's own voice. Today the
    owners can name anyone who has signed in. A lane with several owners at
    birth waits on this (law 55).
- **Open after the third pass, not decided:**
  - a change across parts that lands whole or not at all: a group of acts
    that the gate takes all or none. Not built and not traced (answer 5);
  - who may send an act that takes T once its voices are in;
  - where an act that takes T sits, other than the owner act and the close.
    The Lean mend puts an end where the thing it ends sits, so an erase by T
    sits on the part of the bytes (the proofs report, section 9);
  - a closed lane whose quorum is gone while its timer is off, and a base
    whose owners are all lost. Nobody can erase another's bytes there
    (answer 12). While its owners can still reach T, they may switch the
    timer on (Q15);
  - the ending of a sign-in way. With one challenger it removes the owners
    who signed in only through it, though law 30 says that it ends no
    ownership by itself (the proofs report, section 3);
  - finer counts, such as a limit on one agent, and what a limit may count
    (law 43);
  - what the base's rule on adding a key may ask for, such as a second
    sign-in way or a wait (law 56);
  - the exact bytes of the stored owner state and permission, which briefs A
    and H write (laws 17, 26, 29);
  - a hand for revoking keys at once, for a base that wants one security
    officer (Q3);
  - whether a release is a value of a lend or a kind of its own (law 45);
  - whose count a run's or a stored reaction's acts go to when the person at
    the root of its lend is not the one it acts for (law 43; Q12 settled it
    for an agent's count and refusals, and 3rd A for an agent's bytes).
- **Later, from the sixth pass.** Each is due before a second person, can be
  designed now, and is listed with what it waits on in
  [later.md](../proposal/waist1-machine-2026-12-15/run-5/later.md):
  - the size of one act as a number of the base and of a lane (laws 9, 49,
    50). The first list of fields has one word for what a limit counts,
    items started. When the numbers arrive, the code's ceiling is raised in
    that release and the number of law 49 becomes the base's default;
  - the place in a permission that lets someone who is not an owner give to
    everyone (law 24), once the machine holds a party that is everyone;
  - the copy of the base's rows on every task, for readers (13 Oct);
  - a piece of the policy by which the base's owners hold a rules edition
    back. Today a new edition applies when its code is deployed;
  - the stored form of a hold on bytes: it keeps its act's sender and what
    the act stood on, and who may erase alone is read from those (law 47);
  - a door's signature on a record, and a void by T, before a second program
    appends to a depot (law 58).
- **Not proved yet:** weights, the two after-state rules, parts, and every
  change of the second pass. The math so far covers equal voices and removal
  only, on toy models ([MATH-ARC.md](archive-2026-12-20:proofs/MATH-ARC.md), T11). In the second pass
  one session swept laws 17, 18 and 21 by script, over two to five owners
  with weights of one to five: every removal under law 21 left a state that
  meets law 18, and none let one remaining owner act alone while two or more
  remained. Nothing else of the second pass was run, and the two Lean
  sessions' files were not read by the session that wrote this page.

  On 15 December two sessions built the machine of [MACHINE.md](MACHINE.md)
  in Lean (`proofs/Machine/`) and proved 46 statements about it, on these
  laws as they stood before the third pass. Nothing of the third pass is
  proved. The session that wrote the third pass read their two reports
  ([the core](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/core-report.md),
  [the proofs](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/proofs-report.md))
  and none of the Lean. Three holes that the proofs report found in that
  core were mended the same day, and eleven statements added, all proved,
  again on the laws before the third pass (the proofs report, section 9).
  On the mended core an "I am here" closes the window of a revoked key in
  its lane; law 58's bound on a door's lag closes it where no newer act
  comes.

  Nothing of the fourth pass is proved: run 3 holds the Lean against it
  ([OPENER.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/OPENER.md)).
- **Unverified:** that the door's stamp costs no extra hop, that an
  overnight Lean tree models several keys as one voice, and that each task
  can hold the people's standing and keys by base point at the size of a
  real deployment (answer 11).
- **The nine final-pass lines (Sid said yes on 14 Dec without reading them):**
  he has since chosen among options for laws 13, 21 and 50 (calls 4, 3
  and 7). Laws 7, 14, 16, 23 and 27 were reworded, and law 10 removed, on the
  list, with no options put to him.

## The eleven locks

| Lock | What he decided | Replaces or answers |
|---|---|---|
| 1 | A metered interpreter of about 16 operations in the core; the Clojure compiler is data in the base | FORK 5 in outline |
| 2 | The door stamps the rules edition and the base point; a second run re-judges | FORK 1, Packet B3 and B6, Path-2 calls #4 and #7 |
| 3 | Weighted voices against T, five acts, three after-state rules; 8 Dec `:system`-only limits retired | Packet B1, B2, B4, Path-2 call #6 |
| 4 | An opt-in silence timer, off by default | FORK 2 |
| 5 | A give stands; the gate records who gave | Packet B7, Path-2 call #5 |
| 6 | Keys only for a voice on the base's fixed path and opt-in lanes; tokens never enter a line; an erasable email vault | FORK 7, Packet B8, 19 Nov for those voices |
| 7 | Parts inside a lane, per-part numbers, a part read whole | FORK 3, FORK 4, Packet B9 |
| 8 | Three states for a fact row | — |
| 9 | Bytes beside the line by the writer's choice, erasable by the writer or the lane's owners; no lifetime total | Packet B5 |
| 10 | Reactions inside and outside; optional `:replaces`, `:based-on` kept | FORK 6, Path-2 call #3 |
| 11 | A refused act is read by its sender and the lane's owners | Packet B12 |

Calls 1 and 2 below turn parts of lock 3.

## The second pass, 14 December

His words are as he typed them.

| Call | What he chose | His words | Laws |
|---|---|---|---|
| 1 | One owner act states the whole change; T and every weight are at least 1; the act names the owner state it was written against | "yeah i agree to these four chages sgtm" | 17 |
| 2 | The code holds no rule that an owner can be removed by the rest (the third of three options) | "C" | 18 |
| 3 | Silence: any one owner challenges; only her own fixed-path act stops the clock; removal at the lower of T and the remaining weight, with no weight changed | "i do agree with 5 to 7" | 21 |
| 4 | A rule that reads its part runs only for senders who may see it, and refuses the others (the first of two options) | "A" | 13 |
| 5 | Four rulings of 26–28 November go back onto this page | "1. yes to all 4" | 24–28 |
| 6 | An owner holds every part of her lane (the first of two options) | "X" | 28 |
| 7 | One owner alone for what another owner can undo; T for what cannot be undone or changes voting (the first of two options) | "this is right to me non blocking on benial stuff and blocking on destructive permanent ones" | 52, 32, 47, 48, 50 |
| 8 | A closed lane still takes acts that only take away (the first of two options) | "for the one choice A" | 20 |

- **Call 5's words** were typed to another session and pasted into this one by
  him.
- **The list** covered laws 3, 5, 7, 9, 10, 14, 16, 19, 23, 30, 36, 37, 39,
  43, 45, 46 and 49, and parts of laws 13, 21 and 32. His word for it: "ok i
  am ready to update the laws with this".
- **Two tightenings he left to the session** ("up to you"): the owner state
  that an owner act names includes the weights, T and the timer's setting, and
  only a taken act stops the silence clock.
- **After the list:** laws 3, 17, 19, 21 and 52 were tightened on another
  session's review of this page's diff, which he passed on with no words of
  his own. Two of them widen a rule. Law 3 lets a verdict read the base for a
  person named on the fixed path, so that law 16 can be checked when an owner
  is added. Law 19 now says where limits and stored rules apply, and nowhere
  else, so that a limit cannot block the erasing of bytes in a closed lane
  (call 8).

## The third pass, 15 December

His words are as he typed them. The questions, with their traces, are in
[PASS-3.md](archive-2026-12-20:history/proofs-2026-12/PASS-3.md).

| Answer | What he chose | His words | Laws |
|---|---|---|---|
| 1 | P2. Every act that takes T passes in one way: a voice is its own act and lands first, the act lands after, and a voice is signed where signatures are on (the first of two options) | "A" | 17, 32, 53 |
| 2 | P3. An "I am here" is signed where signatures are on; it exists with the timer off; a challenge is signed too | "A yes yes" | 21, 32 |
| 3 | P5. What "stale" means is a rule of the part, with "not the latest row of its cell" as the default (X, the first of two options, when the question was put again) | "I will P5 - X .. we need the full spectrum" | 39 |
| 4 | P7. The base's policy changes by T unless handed by T; a further key is signed by a key she already has; the base's owners may revoke a key by T | "yes b B" | 22, 52, 56 |
| 5 | P11. One act, one part (the first of three options) | "A" | 57 |
| 6 | P12. The base's owners decide who may make a lane, as data (the first of two options) | "A" | 3, 19, 55 |
| 7 | The list of 18 lines, as it was sorted for him | "yes to the list" | below |
| 8 | Call #1. The act's id is made from the sender and a value she picks, with the digest kept beside it (the third of three options) | "I agree with all the recommends" | 54 |
| 9 | Call #8. Several tasks from day one | the same line | section L |
| 10 | Call #9. Two depots and two gates stay; L15 goes in for the controls that a verdict reads | the same line | 36, section K |
| 11 | How a gate reads a person's standing and keys: each task holds them, by base point (the first of three ways) | the same line | 3, section K |
| 12 | P6. Removal by silence still works in a closed lane (the second of two options) | the same line | 20 |
| 13 | P10. A rule reads through what its sender may see | the same line | 13 |
| 14 | P14. Four things the laws assume of a door | the same line | 58 |
| 15 | Law 58 bounds a door's time behind as well as ahead | a paste, below | 58 |

- **How they were put.** Answers 1 to 7 came one at a time. Answers 8 to 14
  were put together, at his word: "show me all at onece na i am sleeepy and
  want to complet this job". Each came with a session's recommendation, and
  he took all seven in one line. Answers 8 and 9 were marked for him as
  one-way doors.
- **P5 was put twice.** First as three meanings of "stale", each fixed in the
  code. His words: "why is it a waist 1 question? what is the spectrum choice
  preserved herer?" It was put again as X (a rule of the part, with a
  default) or Y (in the code). His line of 13 October on conflicts stands
  beside X: "we are providing only a spectrum" (‹e2275efa›).
- **After P5, each question was held against a set of tests before it was
  put.** His words: "if i had not asked then this would have been approved
  and put in". The tests are in a manual skill made that day on his word
  (`.agents/skills/decision-sitting/SKILL.md`). What they changed from
  `PASS-3.md`:
  - P7 gained the question of how a key is added, which the page did not
    ask;
  - P11's premise was mended: law 5's "list of parts" meant the act's
    fields;
  - P12 was put as "who decides", and took in his rulings of 2 December on
    lanes that an agent makes;
  - P8 was folded into law 52's defaults, and L9 was replaced;
  - L15 was held for call #9, and L18 went into call #1;
  - P14's "flood control never drops" became "always leaves room".
- **After answer 1 he asked "whats a voice?".** It was explained, and he was
  told that his A was his to turn. He did not turn it.
- **Stated lines.** Each was put to him with no choice to make, and he
  stopped none:
  - under P2: that a voice lands first is forced by law 2; that a voice dies
    with the owner state, can be taken back and cannot be lent are defaults
    (law 53);
  - under P7: the policy and the keys are not parts, and handing a piece of
    the policy takes T (laws 22, 56);
  - under P11: "fields" for "parts" in law 5;
  - under P12: a lane is born with one owner, its id comes from its maker,
    and a cap on lanes is the door's pacing (law 55);
  - with answers 8 to 14: P1 (law 36), P4 (law 21), P13 (law 9) and P8
    (law 52).
- **The list** was shown in four groups:
  - forced by a law already on the page: L1, L2, L3, L4, L7, L10, L12, L14,
    L16, L19 and the first half of L11;
  - changed by his answers: the second half of L11, L18 and L9;
  - a floor with a number that is data: L5, L6, L13 and L17;
  - held: L15, which went in at answer 10.

  It reaches laws 3, 7, 18, 19, 21, 26, 28, 30, 32, 36, 37, 39, 42 to 47, 50
  and 52.
- **A session's, inside the list:** in L19, that a giver sees a permission
  only while the permission she gave it from stands; in L13 and L17, two
  catches from another session's text (a limit that rises with the cap, and
  a refused act after a large upload); in L9, the default list in place of a
  reworded reason.
- **A session's, inside the laws:** every wording; in law 53, that a voice
  keeps its owner state apart from what it agrees to; in law 21, "a voice of
  hers on any act that takes T" for P4, which was put to him as "any taken
  act of hers on the fixed path" (whether her own challenge counts is left
  open in section L); in law 17, that the place of the other acts that take
  T is left open; in law 32, the acts named in brackets.
- **Answer 15 came after the page was first committed.** The session that
  mended the Lean core had found that a stamp behind does what a stamp ahead
  does: on a quiet fixed path one owner, with two challenges stamped in the
  past, removes the other owners at once (the proofs report, section 9). He
  was asked: "Should law 58 bound a door's time behind as well as ahead?"
  His answer was a paste of a session's text («f6f5c7f7»), with no words of
  his own beside it: "Yes. Law 58 bounds a door's time on both sides: the
  time a door stamps is within a stated distance of the time the act reaches
  the depot, behind as well as ahead. Move "how far behind a door's time may
  be" out of section L's open list. The distance itself stays unchosen."
- **A second session** put the same questions to him at the same time. Six of
  the tests came from its text, which he pasted in. The two catches above
  were read from that text in the record. What he answered there is not on
  this page.

## The fourth pass, 15 December

Every point that run 2 left for him (248, in twelve files) was put in one
ledger ([ledger.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/ledger.md))
and sorted into questions
([sitting-2.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/sitting-2.md)).
His words are kept beside what he was shown in
[sitting-2-answers.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/sitting-2-answers.md).

| Q | What he chose | His words | Laws |
|---|---|---|---|
| 1 | An act names the ids of what it stands on, and the verdict reads only those (A) | "1 A" (‹02f40e03›) | 59 |
| 2 | Four kinds of place; an act on a person's keys is signed by a key of hers, her first key apart (A) | "I have read the other questions, 2, 3, and 4, and I agree with the recommendations." (‹f44774a7›) | 32, 36, 57 |
| 3 | Changing the base's policy, handing a piece of it and revoking another's key take T in the code; giving a permission stays a default | the same line | 22, 28, 52 |
| 4 | Any taken act of hers on the fixed path stops her clock, as the default of a setting | the same line | 17, 21, section K |
| 5 | Whose agent an agent is: a fact of the base that only its person sets, apart from her lends (turned) | "Anything that I have not directly commented on, I agree with the recommended options that have been put there." (‹f44774a7›); to the turn, "yeah yes to all these a-h" | 24, 40, 43, 55, 60 |
| 6 | The making act lends nothing; the agent stands in its draft on its lend in the base (turned) | the same two lines | 3, 55, section K |
| 7 | Not his: moved off as forced | "But why is this the waist1 question?" (‹02f40e03›) | 45 |
| 8 | Eight lines that differed from what he had been shown | "Anything that I have not directly commented on, …" | the opening, 5, 9, 40, 55, 58, sections K and L |
| 9 | The act id: 16 bytes, one hash of the sender, the lane and her pick | the same line | 54 |
| 10 | The signature rides beside the act; the scheme is a value of the key | the same line | 32 |
| 11 | Six stored forms, with rows 3, 4 and 5 turned | the same line; to the turns, "yes to all these a-h" | 5, 7, 17, 26, 29, 38 |
| 12 | An agent's count and refusals go to the person whose agent it is | "yeah yes to all these a-h" | 40, 43 |
| 13 | A voice is used up by the one act it lets through | the same line | 53 |
| 14 | A person who holds no key may add a new first key once the base's owners allow it, by T | the same line | 16, 56 |
| 15 | A closed lane's owners may still switch the silence timer on, by T | the same line | 20 |
| 16 | Six lines of this page | "and the 6 lines" | 9, 21, 22, 53, 54, 55, section K |

- **How they were put.** One page of eleven questions; then, after he asked
  how far the sort could be trusted (‹8d302152›), a second read of every
  row the first sort had folded away from him. That read turned Q5, Q6 and
  Q11 and added Q12 to Q16; the turns and the new questions were put as one
  list lettered A to H with six lines, and he took them in one line. Q7 was
  moved off after he asked why it was a Waist 1 question.
- **His words.** ‹f44774a7› and ‹02f40e03› are held in the record in
  another session ("native language neon"); the same words reached the
  session that wrote this pass. His last two lines were typed in that
  session: "yeah yes to all these a-h, and the 6 lines … go ahead update the
  ledger and sitting page commit all please" and "Yes — draft the LAWS.md
  update from my answers and commit".
- **Forced, a session's, his to stop:** law 45, that stored code writes only
  inside its lane and a write into another lane goes as an intent (Q7);
  law 53, that a dead voice is kept, not refused, and still stops her clock;
  law 59, that a row is never something an act stands on (laws 13, 17, 39).
- **A session's, inside the laws:** every wording; in law 9, the list of
  today's numbers; in law 16, "when she is seated", drawn from Q14; in
  law 43, that a run's or a stored reaction's count stays with the person at
  the root of its lend, which Q12 did not ask; in law 60, "until it is kept,
  a lend to an agent is a lend to someone else's agent", shown under Q5's
  turn.

## The fifth pass, 15 December

Run 3 left two points for him, rows K253 (with K315) and K283 of the
[ledger](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/ledger.md), on
its page for him
([MORNING.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/MORNING.md)),
and one wording that held no pick (K250). His replies are kept whole in
[replies-after-run-3.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/replies-after-run-3.md).

| R | What he chose | His words | Laws |
|---|---|---|---|
| 1 | An agent's id is one 16-byte hash of its person and a value she picks, so an agent is one person's by its id (K253: of the ledger's three roads, the second) | "An agent instance's ID is a 16-byte hash of (person, pick), matching act and lane IDs (law 54). One person per agent instance is fixed by construction (no squatting); shared agent blueprints stay ordinary data in Softland; cross-person service agents belong to their creator person and others can still lend to them when allowed by law 24." | 54, 60 |
| 2 | An item's id is one opaque 16-byte hash of the act's id and its index; the refusals for "not yours" and "not found" read the same (K283) | "Every started item's ID (permission, hold, voice, etc.) is derived as an opaque 16-byte hash of (act-id, index) — NOT a raw [act-id, index] pair — closing hidden-item probing leaks and keeping retries deterministic. Refusals for "not yours" and "not found" stay indistinguishable." | 26, 54, 59 |
| 3 | Law 3 names the base's record of whose agent an agent is (K250) | "Also ok to apply K250 (law 3 wording matching Q5/law 60)" | 3 |

- **How they were put.** No packet and no sitting. The two rows were on
  run 3's page for him with the roads the ledger names. He typed "my
  replies they are" and pasted the three replies under it; they were not
  yet in the record when this was written.
- **Forced, a session's, his to stop:** in law 60, that the gate checks an
  agent's id against the person who records it and refuses a record under
  an id not made from her. It is how "fixed by construction" holds, as
  law 54 holds it for an act's id, and it answers the other half of K253:
  a second person's claim on the same agent is refused.
- **A session's, inside the laws:** every wording; "agent" for his "agent
  instance"; in law 59, the place of his line on the two refusals; in
  law 3, "as the base holds that fact at that point".
- **Not built and not proved.** `MACHINE.md` and the Lean core (edition 2,
  frozen at `d7a609cc`) do not hold this pass: ids there are plain numbers,
  and the policy can hold two persons for one agent. Both are on the list
  for the core's next edition
  ([next-edition.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/next-edition.md)).

## The sixth pass, 16 December

Eleven questions on the stored form stood before the first kept act
([START-sitting-3.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-5/START-sitting-3.md)).
His words are kept beside what he was shown in
[sitting-3-answers.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-5/sitting-3-answers.md).

| | What he chose, or let stand | His words | Laws |
|---|---|---|---|
| 3rd A | The writer of bytes that an agent uploads is the person whose agent it is (K318) | "person" | 47 |
| 3rd B | Road (b): the base's first owner sends its first acts herself, at deploy | "road b" | 16, 23, 31, 56 |
| 3rd C1 | 32 tasks | "c1: 32" | section L |
| 3rd C2 | The readers' copy of the base is built later | "c2: later" | section K |
| 3rd C3 | Yes to brief H's design, with its note of 16 December | "c3: yes" | none |
| 3rd line 1 | The lend rule of `fix/store-confirmed-bugs` is not carried into the new gate | "okk approved" | none: laws 24 and 60 already say it |
| 3rd line 2 | `:based-on` holds pairs of an id and a whole number, and nothing else | "yessss" | 39 |
| 3rd line 3 | The code's ceilings are set for about a tenth of a second a thing | "its fine for us to agree on this and i do" | 49 |
| 3rd line 4 | Inside what a voice agrees to, an act's own items are named by their place | "okk" | 53 |
| 3rd line 5 | A lane's size numbers come later, as data | "okk" | section L |
| 3rd line 6 | A closed lane takes any voice; a voice gains no field | "okk" | 20 |
| 3rd line 7 | Option b stands; in the first list of fields the right to give reaches named parties, and only an owner gives to everyone | "yeah seems correct" | 24 |

- **How they were put.** Both `decision-sitting` and `design-pitfalls` were
  run over all eleven first, his earlier lines were searched, and each was
  held against the ten statements that Lean proved false of the frozen core.
  Seven were then put as lines with no choice to make, and three as
  questions, one at a time. The sign-in stamp of the base's first acts was
  put inside 3rd B.
- **He asked back on lines 1, 2, 3 and 7.** Line 2 had been grounded on his
  ruling of 6 October, which he did not remember the reason for. It was put
  again from the problem: the field must hold no free content, since no
  limit, rule or voice covers it. Lines 3 and 5 were put again as one range:
  the size of one act at three levels, of which the first list of fields has
  only the code's.
- **Forced, a session's, his to stop:** in law 20, that a closed lane takes
  the narrowing of a permission, as it takes its ending (laws 19 and 25;
  ledger K321); in law 31, "the id of who signed in" for "person id", since
  for an agent's act no person is in the outcome (law 60; `shapes.md`, F3);
  in law 57, "one person's record" for "one person's keys", since the record
  of whose agents are hers and her right to make lanes sit there too (laws
  55 and 60; `shapes.md`, F2).
- **A session's, inside the laws:** every wording; in law 23, "only in
  the base" for the deploy's sign-in outcome, which he was shown under
  3rd B; in law 24,
  "named parties" for the people, agents and runs a right is passed to; in
  law 39, that "points inside the part" is dropped; in law 47, that a run's
  bytes stay with the person at the root of its lend, which 3rd A did not
  ask; in law 49, "never lowered while an edition that took more is read".
- **After the table of answers** he pasted a reply with no words of his own
  beside it; the record could not yet say who wrote it. It took the table,
  five lines a session had added while writing (three of them are the
  forced wordings above; that law 39 drops "points inside the part"; that a
  cover of one exact act is used up by the act it lets through), 60 agents
  for the core's fourth edition, and `path2/store` for his merges. It
  turned one line: the deploy's sign-in outcome was written as taken "while
  the base's policy holds no sign-in way", and is now a lock that closes
  once: "only until the base's policy has ever held a sign-in way (once one
  is added, :deploy is refused forever), and only for the first owner"
  (law 23).
- **Not built and not proved.** The frozen core (edition 3, `af839ec6`)
  starts the base from a given state, holds no party that is everyone, and
  takes a voice in a closed lane by the level of what it is for. Each is a
  line for its fourth edition.

# Softland — Laws of Waist 1

Written 14 December 2026, from the session in which Sid answered the Waist 1
questions (13–14 December). Changed the same day in a second pass: two Lean
sessions tested the 51 laws for contradictions, and Sid went through what they
found. Waist 1 is what the compiled code holds whatever any data says. Waist 2,
what the base holds on day one as data, is not on this page: Sid deferred it on
14 December.

**What is his and what is a session's.** Every wording is a session's. The tag
on each law names what stands behind it:

- an **S** or **F** number is a statement he approved on 11 December
  ([pages/3-statements.md](pages/3-statements.md));
- **lock n** is one of his eleven decisions of 13–14 December, listed at the
  end;
- **call n** is one of his eight choices in the second pass, listed at the end
  with his words;
- **list** is a line of the second pass that was put to him with no choice to
  make, in one list. He approved the list whole. These lines are his to turn;
- **Nov n** is entry n of his decisions of 26–28 November
  ([../src-store/README.md](../src-store/README.md)), which the first writing
  of this page had shortened;
- **FP** is one of nine lines of the first writing's final pass. He said "yes
  to all" to them on 14 December and said that he did not look them over.
  Section L says where each stands now.

**Numbers.** A law keeps the number it had in the first writing. Law 10 is
removed and its number is not reused. Law 52 was added in the second pass and
sits in section D.

Nothing here is built. Section L says what is not proved and what is not
verified.

## A. The record

1. A line only grows. An act in a line is never erased, and an undo is a new
   act. What can be erased sits beside the lines (I). *(F1)*
2. Every act is judged once, by the state before it, and is kept whether taken
   or refused. A refused act changes nothing. *(F2, S33)*
3. Lanes have no order between them. A verdict reads only its own lane's past,
   the base's policy at the act's base point and, for a person who signs or
   is named on the fixed path, her sign-in standing and keys as the base holds
   them at that point (laws 16, 32). *(F4, lock 2, list)*
4. A second run of the gates over the depots gives the same tables.
   *(13 Oct, lock 2)*

## B. Judging

5. Before the depot, the door stamps four things on an act: the act id, the
   time, the rules edition, and the base point. It stamps only a base point
   that exists. The maker's `:version` names only the act's list of parts.
   *(lock 2, list)*
6. An old act keeps its answer when the code changes. Every shipped rules
   edition stays runnable. *(S66, lock 2)*
7. Each part keeps the newest base point and rules edition it has judged by,
   and never judges below them: an act is judged at the later of its own
   stamps and what its part has reached. The fixed path keeps its own. Only a
   taken act moves them. *(FP3, list)*
8. Anything from outside that a verdict needs, such as the time or a
   provider's keys, enters as a fact sealed into a line. No verdict reads
   anything outside a line. *(locks 2, 9)*
9. The base's policy reaches every lane, and a lane can lift none of it. The
   policy holds sign-in ways, caps and global rules, and does not grow with
   the number of people. *(S25, lock 7, list)*
10. *Removed in the second pass.* It said that a base change that widens what
    is accepted cannot be tried first on a live lane. Laws 9 and 13 already
    say so: the base's policy reaches every lane, and a lane's own rules can
    only refuse more. A change is tried in a draft lane. *(FP4, list)*

## C. Stored code

11. The core holds one small interpreter with a fixed set of operations. Each
    has a bounded cost in steps and bytes, and none does I/O. An edition's
    operations keep their meaning and cost for good. *(lock 1)*
12. The interpreter runs lane rules and index folds in the gate, sign-in
    verifiers at the door, and stored reactions in the core's runner.
    *(locks 1, 6, 10)*
13. A stored rule can only refuse, and it judges only ordinary writes into its
    own part. A rule that reads its part reads it as that part's readers may
    see it, and runs only for a sender who may see the part: it refuses any
    other sender. A rule that looks only at the act runs for every sender. No
    rule reads an index. *(FP1, locks 3, 7, call 4, list)*
14. An index fold never refuses or delays a write: a write never waits for a
    fold and never fails because of one. A fold that fails marks only its own
    index stale. Folds are per part. *(FP2, lock 7, list)*
15. The gate makes no calls out. A call out is an intent on a line; a worker
    outside performs it and writes the result back as an act. *(locks 1, 2)*

## D. Owners — the fixed path

16. Only a person is an owner. She must have signed in first; the base's first
    owner, named at deploy (law 23), is the one exception. In the base, and in
    a lane that has opted in to signatures, she must have registered a key.
    *(FP5, lock 6, list)*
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

    The **fixed path** is these two acts, the voices on them, and the
    challenge and "I am here" of law 21.
18. An owner act is judged by the state it leaves, in every lane alike:
    *(lock 3, S73, call 2)*
    - the owners left can reach T;
    - with two or more owners, none reaches T alone.

    Whether one owner's voice is needed for every change is the owners' own
    choice of weights and T. The code holds no rule on it, for the base or for
    any other lane.
19. A lane limit applies only to ordinary writes into parts and to the giving
    of permissions, and a stored rule only to ordinary writes into its own
    part (law 13). Neither applies to anything else: the fixed path, an act
    that only takes away (the ending of a permission, the erasing of bytes,
    the revoking of a key), or the setting and lifting of rules, limits and
    settings, the base's global rules among them. *(lock 3, list)*
20. Closing takes T. A closed lane stays readable, and still takes acts that
    only take away: the ending of a permission and the erasing of bytes beside
    the line. The base never closes. *(lock 3, S72, S50, call 8)*
21. By T, a lane's owners may switch on a silence timer with a set time. It is
    off by default. *(lock 4, FP6, call 3, list)*
    - Any one owner may challenge another. Nobody else may.
    - Only a taken act of hers on the fixed path stops the clock: an "I am
      here", which nothing can refuse while she is an owner, or her voice on
      an owner act.
    - Once her time has run out, an owner act may remove her, and any other
      owner whose time has run out, without their voices. It needs the lower
      of T and the weight of the owners who remain. T becomes that same
      number, and it changes nothing else: no weight, no other ownership, no
      setting.
    - The fixed path's clock only moves forward, by taken acts. A challenge
      starts at the later of that clock and its own door stamp, and a removal
      counts the later of the two as now.
22. A change to the base's global rules takes T, unless the base's owners
    handed that part to someone. *(lock 3, S45)*
23. Whoever deploys names the base's first owner, with her key. `:system` owns
    nothing and holds nothing; it is only the name the software writes under,
    and it never writes a fact into a part. *(FP9, S71, list)*

Added in the second pass:

52. One owner alone can do what another owner can undo: write the lane's
    settings and limits, set and lift stored rules, end an ordinary
    permission. What cannot be undone, or changes how voices are counted,
    takes T: the owner act, the close, erasing another's bytes (law 47) or
    another's entry in the email vault (law 48), and a change to the base's
    global rules (law 22). *(call 7, Nov 6, 7 Dec)*

## E. Permissions

24. A permission comes only from someone who holds it. Nobody raises her own
    standing. Passing a right to another person needs the right to give it,
    which a permission carries or not; lending what one holds to one's own
    agent or run comes with holding it. *(S29, S31, Nov 3)*
25. What is lent only narrows, is capped by what its lenders hold now, and
    falls when a lender ends. Agents, runs and stored reactions only borrow.
    What a borrower passes on is lent from her borrow. Nothing lent can end
    what it was lent from. *(S32, S59, S74, Nov 4)*
26. A give to a person stands on its own unless it was lent. The gate never
    ends it because its giver ended. Every permission, an ownership among
    them, has its own id and keeps the name of who gave it. Ended is ended:
    giving again is a new permission with a new id, and nothing lent from the
    old one comes back. *(lock 5, Nov 1, 4 and 6)*
27. Removing an owner ends her ownership only: what she lent from it falls,
    what she gave stands, and any other permission she holds stays until it is
    ended. *(FP7, Nov 4)*
28. An owner sees, writes and can give on every part of her lane, and sees
    every permission in it. A permission can be ended by its holder, by its
    giver while her own still stands, by a lender above it and, if it is an
    ordinary one, by any one owner. An ownership is ended only by an owner
    act. *(Nov 5, 7 Dec, lock 5, call 6)*
29. See and write are separate rights, per part. *(lock 7)*

## F. Identity

30. A sign-in way is stored code in the base, run at the door. It establishes
    who you are as of the act's base point. Revoking it stops sign-ins through
    it from that point on. It ends no ownership and no permission by itself;
    those are ended by acts of their own. *(lock 6, list)*
31. A provider's token or an email never enters a line. Only the outcome does:
    person id, which verifier, base point. *(lock 6)*
32. A key signature, checked by fixed code, is required for a voice on the
    base's fixed path and in lanes that opt in, which takes T (law 17). Every
    other act is unsigned. The base is the only authority on a person's key:
    the gate checks a signature against the key the base holds at the act's
    base point, never on a door's word, and a key revoked in the base stops
    working in every lane. *(lock 6, call 7, list)*
33. Keys belong to a person, and weight belongs to the owner. Several keys are
    one voice. *(lock 6)*

## G. Parts and reading

34. A fact sits at `[lane part entity key]`. The lane is the one order, and a
    part is the unit of audience. *(lock 7)*
35. A part is read whole. Whoever may see it reads all it ever said, and
    readers with the same clearance see the same thing. *(lock 7)*
36. Every lane-wide number is per part or hidden: stamps, base points, counts,
    limits, reverse indexes, refusal receipts. *(lock 7, list)*
37. The store serves a part only to those who may see it, at every hop of a
    read through layers and at any past point. Layers are put together at
    read; a verdict never reads through them. A holder can still retell what
    she read. *(S34, S55, list)*
38. A fact row has three states: value, hide, inherit. *(lock 8)*
39. `:replaces` is optional and needs see. With it, a stale write is refused.
    Without it, both writes are kept, the conflict is raised, and which one
    shows as newest is worked out at read, as a default that can change.
    `:based-on` is kept on every act, points inside the part, and a read can
    give it back. *(lock 10, 27 Nov, list)*
40. A refused act is read by its sender and the lane's owners and by nobody
    else. Her receipt shows no hidden count, and she can raise it.
    *(lock 11, S33)*

## H. Reactions

41. Reactions run outside, as any party with a lent permission, and inside,
    where the core runs a stored reaction when an act lands. *(lock 10)*
42. A stored reaction is a party that someone installed and lent to, and it
    falls with its lender. The core stamps the cause on each act it sends, so
    a second run does not fire it twice. A person's own acts carry no cause
    part. *(lock 10, 2 Dec)*
43. One count applies to every party, whether a person, an outside agent or a
    stored reaction. It is kept per lender and per part, and its lender
    answers for it. *(lock 10, list; not built today)*
44. A chain of causes has a maximum length, and no shared pool exists that one
    party can drain for the others. *(lock 10)*
45. Stored code run by the core writes only into the part it read. Writing to
    another part, to another lane or out to the network needs a release from a
    person who may see the source. The release is lent, and ends when she
    loses that see. A person is never held back by this. *(lock 10, list)*

## I. Beside the lines

46. A writer may put bytes beside the line and write only their digest into
    the line. Reading the bytes needs see on the fact that names them. A hold
    on bytes is per part and is made only by uploading them: naming a digest
    gives nothing. The digest is salted, so that once the bytes are gone it
    cannot confirm a guess. No verdict reads the bytes. *(lock 9, list)*
47. The writer can erase her own bytes, and the lane's owners can erase
    anyone's by T (law 52). The digest stays. Erasing one hold never removes
    another, in another part or in another lane. *(lock 9, call 7)*
48. Two stores can erase: this one and the email vault. Nothing else can. A
    person erases her own entry in the vault, and the base's owners can erase
    another's by T. *(locks 6, 9, call 7)*

## J. Limits

49. The code holds ceilings on one act and one turn. The door turns a flood
    away before the depot, and what it turns away is not an act.
    *(as built, lock 9, list)*
50. Any one owner sets the lane's limits, under a cap from the base's policy
    (law 52). *(FP8, call 7)*
51. The code holds no lifetime total for a lane. *(lock 9, S12)*

## K. Older rulings

**Stand:**

- 13 Oct: a second run gives the same tables.
- 26–28 Nov: a give stands unless lent; every permission has its own id;
  passing to a person needs the right to give; four parties may end a
  permission (entries 1, 3, 4 and 5).
- 27 Nov: two writes to one place are both kept, and the conflict is raised
  ([../src/proposal/OPEN-FOR-SID.md](../src/proposal/OPEN-FOR-SID.md), C3).
- 2 Dec: a run is the who, a person's act carries no `:because-of`, and logs
  are kept for good.
- 7 Dec: "any owner and owner is who has all the permissions access". By
  call 6 it reaches every part of her lane.
- 14 Oct: order never uses time.
- 19 Nov: no signatures, outside law 32.
- 9 Oct: a person's id is opaque and her sign-in links can be erased.
- 7 Oct: each lane holds its own copy of what its gate reads, and the two
  speed classes.

**Retired:**

- 8 Dec: only `:system` writes limits.
- 28 Nov: one owner may end another.
- `:system` owns the base.
- The 2 Dec freeze, once the rules-edition stamp is built.

**Changed:**

- 13 Oct: the base's copy on every task becomes the policy part only.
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
- **Three Path-2 shape calls:** the act id, the task count, one depot or two
  ([../NOW.md](../NOW.md), calls #1, #8, #9). How the gate reaches one
  person's sign-in standing and keys in the base (laws 3, 16, 32), without
  every lane holding everyone's, goes with #8 and #9.
- **Chosen when the interpreters are merged:** the exact operations, and the
  mechanisms for laws 43 and 44.
- **Parked in the second pass, not decided:**
  - different kinds of seat that vote on different things, such as "founders
    and investors must each agree". One T cannot say it;
  - a number for each owner power, in place of the one rule of law 52;
  - a stored rule that reads only its sender's own earlier acts, which would
    refuse a second vote at write;
  - how far behind a door may run. Until every door has heard of a base
    change, an act through a slow door is judged by the older rules, and no
    rule of the gate removes that;
  - what the owner tool shows before a voice is given: who could then block
    every change, and what a new owner will be able to read;
  - whether starting an ownership needs the new owner's own voice. Today the
    owners can name anyone who has signed in.
- **Not proved yet:** weights, the two after-state rules, parts, and every
  change of the second pass. The math so far covers equal voices and removal
  only, on toy models ([MATH-ARC.md](MATH-ARC.md), T11). In the second pass
  one session swept laws 17, 18 and 21 by script, over two to five owners
  with weights of one to five: every removal under law 21 left a state that
  meets law 18, and none let one remaining owner act alone while two or more
  remained. Nothing else of the second pass was run, and the two Lean
  sessions' files were not read by the session that wrote this page.
- **Unverified:** that the door's stamp costs no extra hop, and that an
  overnight Lean tree models several keys as one voice.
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

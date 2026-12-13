# Softland — Laws of Waist 1

Written 14 December 2026, from the session in which Sid answered the Waist 1
questions (13–14 December). Waist 1 is what the compiled code holds whatever
any data says. Waist 2, what the base holds on day one as data, is not on this
page: Sid deferred it on 14 December.

**What is his and what is a session's.** Every wording is a session's. The tag
on each law names what stands behind it:

- an **S** or **F** number is a statement he approved on 11 December
  ([pages/3-statements.md](pages/3-statements.md));
- **lock n** is one of his eleven decisions of 13–14 December, listed at the
  end;
- **FP** is one of nine lines of the final pass. He said "yes to all" to them
  on 14 December and said that he did not look them over. They are his to
  turn.

Nothing here is built. Section L says what is not proved and what is not
verified.

## A. The record

1. A line only grows. An act in a line is never erased, and an undo is a new
   act. *(F1; the two exceptions are in I)*
2. Every act is judged once, by the state before it, and is kept whether taken
   or refused. A refused act changes nothing. *(F2, S33)*
3. Lanes have no order between them. A verdict reads only its own lane's past
   and the base's policy at the act's base point. *(F4, lock 2)*
4. A second run of the gates over the depots gives the same tables.
   *(13 Oct, lock 2)*

## B. Judging

5. Before the depot, the door stamps four things on an act: the act id, the
   time, the rules edition, and the base point. The maker's `:version` names
   only the act's list of parts. *(lock 2)*
6. An old act keeps its answer when the code changes. Every shipped rules
   edition stays runnable. *(S66, lock 2)*
7. A lane's base point only moves forward. *(FP3)*
8. Anything from outside that a verdict needs, such as the time or a
   provider's keys, enters as a fact sealed into a line. No verdict reads
   anything outside a line. *(locks 2, 9)*
9. The base's policy reaches every lane, and only that part of the base is
   copied to every task. *(S25, lock 7)*
10. A base change that widens what is accepted cannot be tried first on a live
    lane. *(FP4)*

## C. Stored code

11. The core holds one small interpreter of about 16 operations. It is bounded
    in steps and bytes, does no I/O, and has no BigDecimal literals. An
    edition's operations keep their meaning and cost for good. *(lock 1)*
12. The interpreter runs lane rules and index folds in the gate, sign-in
    verifiers at the door, and stored reactions in the core's runner.
    *(locks 1, 6, 10)*
13. A stored rule can only refuse. It never runs on the five owner acts. It
    reads its part only as that part's readers may see it.
    *(FP1, locks 3, 7)*
14. An index fold never refuses or delays a write. A fold that fails marks
    only its own index stale. Folds are per part. *(FP2, lock 7)*
15. The gate makes no calls out. A call out is an intent on a line; a worker
    outside performs it and writes the result back as an act. *(locks 1, 2)*

## D. Owners — the fixed path

16. Only a person is an owner. She must have signed in first, and in the base
    she must have registered a key. *(FP5, lock 6)*
17. Each owner's voice has a weight, and each lane has a number T. Five acts
    pass only when the voices behind them reach T: add an owner, remove one,
    reweight, change T, close for good. *(lock 3)*
18. Each of the five is judged by the state it leaves: *(lock 3, S73, S44)*
    - the owners left can reach T;
    - with two or more owners, none reaches T alone;
    - in the base with three or more, each owner can still be removed by the
      rest.
19. No lane limit and no stored rule applies to the five. *(lock 3)*
20. Closing takes T. A closed lane stays readable. The base never closes.
    *(lock 3, S72, S50)*
21. By T, a lane's owners may switch on a silence timer. After a challenge and
    the set time with no act of hers in the lane, an owner can be removed
    without her voice. It is off by default, and the removal must meet law 18.
    *(lock 4, FP6)*
22. A change to the base's global rules takes T, unless the base's owners
    handed that part to someone. *(lock 3, S45)*
23. Whoever deploys names the base's first owner, with her key. `:system` owns
    nothing and holds nothing; it is only the name the software writes under.
    *(FP9, S71)*

## E. Permissions

24. A permission comes only from someone who holds it. Nobody raises her own
    standing. *(S29, S31)*
25. What is lent only narrows, is capped by what its lenders hold now, and
    falls when a lender ends. Agents, runs and stored reactions only borrow.
    Nothing lent can end what it was lent from. *(S32, S59, S74)*
26. A give to a person stands on its own. The gate never ends it because its
    giver ended. Every permission keeps the name of who gave it.
    *(lock 5, 26–28 Nov)*
27. Removing an owner ends her ownership only. *(FP7)*
28. Every owner can see every permission in her lane, and any one owner can
    end an ordinary one. *(26–28 Nov, lock 5)*
29. See and write are separate rights, per part. *(lock 7)*

## F. Identity

30. A sign-in way is stored code in the base, run at the door. It establishes
    who you are as of the act's base point. Revoking it ends what it
    established from that point on. *(lock 6)*
31. A provider's token or an email never enters a line. Only the outcome does:
    person id, which verifier, base point. *(lock 6)*
32. A key signature, checked by fixed code, is required for a voice on the
    base's fixed path and in lanes that opt in. Every other act is unsigned.
    *(lock 6)*
33. Keys belong to a person, and weight belongs to the owner. Several keys are
    one voice. *(lock 6)*

## G. Parts and reading

34. A fact sits at `[lane part entity key]`. The lane is the one order, and a
    part is the unit of audience. *(lock 7)*
35. A part is read whole. Whoever may see it reads all it ever said, and
    readers with the same clearance see the same thing. *(lock 7)*
36. Every lane-wide number is per part or hidden: stamps, counts, limits,
    reverse indexes, refusal receipts. *(lock 7)*
37. The store serves a part only to those who may see it, at every hop of a
    read through layers and at any past point. A holder can still retell what
    she read. *(S34, S55)*
38. A fact row has three states: value, hide, inherit. *(lock 8)*
39. `:replaces` is optional and needs see. With it, a stale write is refused;
    without it, both writes are kept. `:based-on` is kept on every act, and a
    read can give it back. *(lock 10)*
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
    stored reaction. Its lender answers for it. *(lock 10; not built today)*
44. A chain of causes has a maximum length, and no shared pool exists that one
    party can drain for the others. *(lock 10)*
45. Stored code run by the core cannot pass what it read to a wider audience,
    or out to the network, without a release from a person entitled to give
    it. A person is never held back by this. *(lock 10)*

## I. Beside the lines

46. A writer may put bytes beside the line and write only their digest into
    the line. Reading the bytes needs see on the fact that names them.
    *(lock 9)*
47. The writer or the lane's owners can erase those bytes. The digest stays.
    Erasing one lane's hold never removes another lane's. *(lock 9)*
48. Two stores can erase: this one and the email vault. Nothing else can.
    *(locks 6, 9)*

## J. Limits

49. The code holds ceilings on one act and one turn. *(as built, lock 9)*
50. A lane's owner sets the lane's limits, under a cap from the base's policy.
    *(FP8)*
51. The code holds no lifetime total for a lane. *(lock 9, S12)*

## K. Older rulings

**Stand:**

- 13 Oct: a second run gives the same tables.
- 26–28 Nov: a give stands.
- 2 Dec: a run is the who, a person's act carries no `:because-of`, and logs
  are kept for good.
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
- S46 is narrowed by law 10.

## L. Not on this page

- **Waist 2.**
- **Three Path-2 shape calls:** the act id, the task count, one depot or two
  ([../NOW.md](../NOW.md), calls #1, #8, #9).
- **Chosen when the interpreters are merged:** the exact operations, and the
  mechanisms for laws 43 and 44.
- **Not proved yet:** weights, the after-state rules, and parts. The math so
  far covers equal voices and removal only, on toy models
  ([MATH-ARC.md](MATH-ARC.md), T11).
- **Unverified:** that the door's stamp costs no extra hop, and that an
  overnight Lean tree models several keys as one voice.
- **Said yes to without reading (Sid, 14 Dec):** the nine final-pass lines,
  marked FP in laws 7, 10, 13, 14, 16, 21, 23, 27 and 50.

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

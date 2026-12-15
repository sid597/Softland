# Sitting 2: what run 2 left for Sid, sorted

Written 15 December 2026 by one session, from [ledger.md](ledger.md). Every
line is a session's. The page decides nothing: a sort is a session's sort,
a recommendation is a recommendation, and each is his to turn. Answers go
into [sitting-2-answers.md](sitting-2-answers.md).

- **Points:** 248, from twelve files of run 2, one row each in the ledger.
- **His:** 27 rows, and 39 more that repeat them. They make **11
  questions**.
- **Not his:** 78 faults go to run 3 (28 more rows repeat them); 20 of
  the 78 rest on what two or more laws force together, and he can stop
  any. 10 choices belong to those who use Softland and become data with a
  default (11 more repeat them). 49 are for later (6 more repeat them),
  13 of them with nothing left to do.
- **Time:** about 30 minutes. Q1 to Q4 block run 3: about 12 minutes. Q5
  to Q7: about 10. Q8 to Q11 are a yes each unless he stops a line.
- **With 12 minutes only:** Q1 to Q4. Run 3 can start on those.
- **What to read:** the questions, about 4100 words. The re-sort and the
  lists at the end are there to check the sort, or to stop a line.

`R2` is `src/proposal/waist1-machine-2026-12-15/run-2`. A build's report
is on its branch, e.g. `path2/conformance:R2/builds/G-report.md`.

## The re-sort

What the tests of `.agents/skills/decision-sitting/SKILL.md` moved. The
ledger's note on each row has the ground.

| What | Ledger | Test | Where it went |
|---|---|---|---|
| P15, a person with no key left | K016, K068, K113, K191 | 1, 3, 5 | Theirs: law 56 already makes it "a rule of the base, as data". Default in the code: "first" means first ever. A is shut by law 32. Its stolen sign-in is closed in Q2. On day one a second key, signed by the first, is what covers a lost key; none of P15's options does |
| P16, the timer and the door's distances | K017, K190 | 9 | A fault, forced by 21, 58: the gate adds the two distances |
| L20, L21, L23, L24, L25, L29, L31, L32 | K018, K019, K021, K022, K023, K028, K030, K032 | 9 | Faults, each forced by laws on the page |
| L26, L30, the cause the core stamps | K024, K029, K039, K060, K193 | 15, 6 | Later: section L already leaves it to the merge of the interpreters. Its line across lanes is Q7 |
| L28, who gives the right to make lanes | K027, K065, K215 | 4 | Theirs: law 52's list already says one owner gives a permission. Where her lend to her agent sits is Q5 |
| L33 and the fusion's five | K033, K148 to K160 | 9, 2 | Faults, forced by 49: ceilings, with numbers in the base's policy. "One rule slot only" dropped. The dead lends wait on Q1 |
| Laws 13 against 39 | K083 | wrong premise | The default on a stale write is a value in the part's slot, not a floor. No rule does more than refuse |
| Whose count a borrower's write goes to | K085, K176 | 1, 3 | Theirs: section L leaves "what a limit may count" open. The default changes what the judge does, so it is said here: a person's own act counts to her, an agent's to the nearest person up its chain. The core's record does this and its judge does not (`proofs/Machine/LawsPairs.lean:1137`, run). The other default is the top of the chain |
| A copy through another person | K072, K147 | 5 | Nothing left: it cannot be closed, and it follows from "a give stands" (lock 5) |
| Reads through layers; the order of a cell's rows; what a limit counts | K092, K203, K204, K226, K218, K228 | 1, 7 | Theirs, each with a default |
| Law 53's defaults; law 44's number | K063, K179, K189, K077, K150, K197 | 3 | Theirs; the default sits in the code until settings come |
| The draft of 2 December | K004, K008, K052 | 1 | No code takes a lane over, so Waist 1 holds nothing for it. A line of Q8 |
| `:system` sends the making act | K053, K164 | 15 | A fault: his words of 2 December do not name `:system`. Forced by 23, 54, 55 |
| Stored forms | K034, K037, K042, K044 | 8, 6, 15 | The place of an act went into Q2; whose agent became Q5; where bytes are stored is later. The number of tasks is later too, and still comes to him before launch, as one number that brief H measures (answer 9; section L) |
| The machine's own test | K242 | 13 | A fault, forced by 54: the page names a fourth thing, the record of ids. The test was its author's |
| "The five laws that failed" | K001 to K008 | 11 | Not one item: law 21 is Q4, law 52 is Q3, law 57 is in Q2, laws 55 and 58 are lines of Q8 |
| P17 | K025 | 5, 10, 12 | Still his (Q7), with the recommendation changed from `PASS-3.md`'s A to C |

## The questions

In the order to take them: first what later questions rest on (Q1, Q2),
then what blocks the most of run 3 (Q3 to Q6), then Q7, which run 3 can
leave open, then the doors that open one way (Q9 to Q11). Q8 changes no
verdict. Names and numbers in a trace are this page's; where
a trace was run, its file and line are given.

### Q1. What an act stands on

**Asked.** Where does a verdict take her standing from? **A**: the act
names the ids it stands on (her permission, her ownership), and the
verdict reads only those. **B**: it names nothing, and the gate finds her
standing in the line. **C**: it may name them; when it names none, the
gate finds a right by a fixed order, and the right it used is kept with
the verdict, for her to read (laws 36, 40).

**Trace.** Run for A and B, in the harness
(`path2/conformance:R2/builds/G-report.md`, lines 285 to 300); C by hand.
Priya owns a lane. She ends a permission on part 5, and her act names
nothing. A: refused, since the verdict does not know her as an owner. B:
taken (law 28). C: taken, and the record says "as owner". Of 30,000
generated acts, 172 had the standing and did not name it, and 85 named a
wrong id while holding a right one. Second, by hand: an agent holds a
write lent by Asha and one lent by Ben, and writes a row that names
neither. B: the gate picks, and nothing kept says whose count it used.
C: the order puts Asha's first, the record says so, and Asha's count is
used for work that may have been for Ben.

**Options.**

- **A.** Her tool must know her ids before she writes; a script that
  forgets one is refused though she has the right. No act uses a right
  its sender did not mean.
- **B.** Nothing to know. When two rights cover an act the gate picks,
  and nothing kept says which.
- **C.** A person or a thin client sends with nothing to know, and a
  tool that cares names. The record says under which right each act was
  done, as in A. An agent with two lenders that names nothing draws on
  whichever the order puts first, and that lender learns it after. The
  search needs a ceiling (law 49): past it the act is refused with "name
  the right".

**Recommended.** C, with one narrowing: the gate picks only among rights
that count to the same person. Where the pick would move another
person's count or lend it refuses and lists them: in the second trace
the agent is told to name Asha's lend or Ben's. C holds A and B inside it (test 2) and breaks no law: the order
is fixed, so a second run picks the same (law 4). C is a reviewing
session's road, not `PASS-3.md`'s. A wins if every act should state its
authority, so that no agent ever acts on a right by default.

**Waits.** The core, builds B and C (257 differences: under C the 172
become taken and the 85 stay refused), the act's list of fields. Until
then the machine stays on A and the differences stay marked.
**Tests.** 12 (A and B both took as given that only the sender can say
the right), 7 (A refuses at write what C keeps), 2, 6, 14; 13: P18 was
written by the session whose machine takes A.
**Ledger.** K031; K153, K221.

### Q2. The place of an act, and the base's own kinds

**Asked.** You answered "one act, one part". Law 57 says "one part of its
lane, or the fixed path". In the base, may the one place also be **the
policy** or **one person's keys**: four kinds of place, carried by every
act as a field? And is an act on a person's keys signed by a key of hers,
her first key apart? **Yes**, or name what to turn.

**Trace.** By hand, not run (`proofs/PASS-3.md:354`, `:293`). Asha signs
in to the base for the first time and adds her first key. With two kinds
of place, that act is on the base's fixed path, where law 32 asks for a
key signature she cannot have: nobody could ever add a first key. Second:
Mallory steals Asha's sign-in and not her key. By law 32's letter a key
act is unsigned, so Mallory revokes Asha's key. With "signed by a key of
hers" she cannot.

**Options.**

- **A. Four kinds of place.** A person sees no difference; her tool says
  where each act goes. If she loses her only key she cannot revoke it
  herself; the base's owners do, by T (law 56).
- **B. Two kinds; the policy and the keys ride on the base's fixed
  path.** Every newcomer's key act moves the clock the owners' silence
  timer reads, and adding a key would answer a challenge (Q4). Laws 19,
  21 and 32 each need an exception.
- **C. They are parts.** Law 28 then lets one owner of the base write
  another person's keys. Against what was stated at answer 4.

**Recommended.** A. Law 56 already calls them "kinds of their own and not
parts". Laws 32 ("every other act is unsigned") and 36 ("every control …
belongs to one part") are reworded to match. B wins if law 57 should stay
at two places.

**Waits.** The core, builds C and F, the harness (no act of the base is
in any history). Until then the Lean's two extra places stay, marked.
**Tests.** 8 (the fixed path would do two jobs), 5, 6; 9: nearly forced
by 7, 56, 57, and put because law 57's words were his.
**Ledger.** K005, K020, K034; K012, K048, K078, K082, K084, K181, K199.

### Q3. Law 52: which owner powers are rules in the code

**Asked.** Changing the base's policy, handing a piece of it, revoking
another person's key: are they **rules** in the code, always by T, as
laws 22 and 56 say and as you answered at P7 ("yes b B")? Or
**defaults** that a base may lower, as law 52's list has them? Beside
it: "one owner alone gives a permission" is a rule in law 28 and a
default in law 52; only giving see was put to you.

**Trace.** By hand, not run. Asha, Ben and Cy own the base: weight 1
each, T 2, the timer on at 7 days. Suppose revoking another's key were
set to one owner. Ben revokes Asha's and Cy's keys and challenges both.
Their "I am here" must be signed, and they have no key and can add none
("first" means first ever). After 7 days Ben
removes them at the lower of T and the weight left, which is 1, and holds
the base alone. Law 18 is got round. As a rule, Ben's revoke needs a
second voice.

**Options.**

- **Rules.** No base can give one person the power to revoke keys, even
  for a security officer. A person always revokes her own. For the
  policy, a hand by T already puts one piece in one person's care.
- **Defaults.** A base sets each number. The people of every lane under
  it, who did not choose, depend on it.

**Recommended.** Rules for the three. Giving a permission stays a
default, and law 28 says "by default": raising that number only makes a
lane stricter. "Defaults" wins for a base that wants one officer to
revoke at once; a hand for revoking would give that under the rule, and
no law has one today.

**Waits.** Build C (both built), F's table, the core. Until then both
readings stay.
**Tests.** 15 (answer 4), 1, 5 (a road round law 18), 4.
**Ledger.** K002, K003; K047, K184, K210.

### Q4. Law 21: what stops her clock

**Asked.** A challenged owner's clock stops on **(a)** an "I am here" or
a voice of hers and nothing else, as law 21 is written? Or **(b)** any
taken act of hers on the fixed path, as it was stated to you at P4? (b)
adds her own challenge of another, an owner act or a close she sends,
and taking a voice back.

**Trace.** The case is run in build C's proof
(`path2/voices:R2/builds/C-report.md`, line 174, its sentence 7). Asha, Ben and Cy own a lane, the timer at 7 days. Ben
challenges Asha. The same day Asha challenges Cy, who has gone quiet,
and sends nothing else. On day 8 Ben sends Asha's removal. (a): taken,
though she acted on the fixed path a week ago. (b): refused; she is
here.

**Options.**

- **(a).** An owner who is present and working loses her seat unless her
  tool sends an "I am here" with everything she does.
- **(b).** One sentence to keep in mind: anything she does on the fixed
  path shows she is here. A challenged owner can stay by challenging
  others (C's report raises it); she is present all the same.
- Between: (a) and her own challenge. The Lean does this today, because
  its form keeps no sender for an owner act or a close.

**Recommended.** (b), as stated («721f360a»: "any taken act of hers on
the fixed path answers a challenge"). The record keeps who sent every
act. (a) wins if being here should be an act that nothing can refuse.

**Waits.** Build C (both built), the core, two statements. Until then
both stay.
**Tests.** 15, 13 (the middle exists for the model's sake); 1: it could
become a setting of the owner state; what is asked is the default.
**Ledger.** K001; K007, K011, K070, K178, K188.

### Q5. Whose agent an agent is

**Asked.** Law 55 has a lane born owned by "the person whose agent made
it", and law 24 speaks of "one's own agent". Nothing kept says whose an
agent is. Is it said by **A**, a lend she makes to her agent in the
base, which every gate reads? Or by **B**, the door, which stamps the
person behind the agent on each act?

**His line.** "the user is registered and cli is not the one binding an
agent to softlant but its stored in softland" (‹71cd66a7›, 2 December).

**Trace.** By hand, not run; the Lean runs an agent's making act only on
a base record written by hand (`R2/mend-core-report.md:235`). Asha's
agent, scout, makes a lane. A: Asha lent "make lanes for me" to scout in
the base, the new lane's gate reads it, and the lane is born Asha's. B:
the door says "scout is Asha's" and the gate believes it; a door that is
wrong makes lanes in her name for anyone's agent, and nothing kept can
show it. Second: Asha holds see on "plans" with no right to give, and
lends it to Ben's agent. If nothing says whose agent that is, it passes
as her own, and Ben reads plans through it.

**Options.**

- **A.** One act in the base for each agent before its first use.
- **B.** No act to send. Who owns a new lane rests on a door's word,
  which law 32 refuses for a key.

**Recommended.** A, and the same lend is what law 24 means by "her own
agent". That second half is this session's; `shapes.md` asks it for
making lanes only. B wins if agents are too many and too short-lived for
an act each.

**Waits.** Q6, law 24's check in the core, build B's input. Until then
the base record written by hand stays.
**Tests.** 15, 5 (a road round the right to give), 14, 6.
**Ledger.** K037; K099, K167, K171, K245.

### Q6. The making act and its lend

**Asked.** Your ruling of 2 December lets the making act "lend to the
agent that asked". Law 57 gives an act one place, and the lane has no
owner to lend from until the act is taken. Does the making act stay the
one act that does both, as law 57's single exception? **Yes**, or
**no**: the owner lends in a second act.

**His line.** When he takes such a lane as his, it "should have its
permissions re checked and presented or revoked automatically so as not
to have a backdoor entry once its mine" (‹23c5e100›, 2 December).

**Trace.** By hand, not run. Asha asks scout to set up a lane and fill
it overnight. Yes: one act; the lane is Asha's, scout holds a lend on
its part and writes. The lend is narrower than owning, she sees it, and
it falls when she ends it. No: scout makes the lane, holds nothing in
it, and waits for Asha. The Lean does this today.

**Options.**

- **Yes.** The agent writes the terms of its own lend. They need a cap:
  what Asha's lend in the base lets it hold in a lane it makes (Q5's A).
- **No.** Safe with nothing more. Unattended work stops at an empty
  lane.

How each meets his line: the lend lives only in the lane the agent made,
a draft, and for now a draft is never taken over (Q8, line 6). Work
enters his own lane by an act of his there, with no permission attached,
so under either answer the backdoor cannot open today. The re-check he
asked for belongs to the act that takes a draft over, left for later.
Until then, under yes, the lend stands in the draft until he ends it.

**Recommended.** Yes, capped by her lend in the base. "No" wins if Q5 is
B, since nothing kept then caps the lend. A group of acts that lands
whole or not at all (section L, open) would later do it with no
exception.

**Waits.** The core's making act, and the rule that judges its shape,
which no build wrote. Until then it lends nothing.
**Tests.** 15, 8 (one act, two jobs), 12, 11.
**Ledger.** K026; K064, K110.

### Q7. A release for a write into another lane

**Asked.** Stored code read lane 1 and writes into lane 2. Law 45 asks a
release from a person who may see the source, and lane 2's gate reads
only lane 2 (law 3). Who checks the release? **A**: the core's runner,
in lane 1, and lane 2's gate believes it. **B**: lane 2's gate, with the
release kept in lane 2. **C**: no release crosses lanes; the reaction
leaves an intent in lane 1, and a party with standing in lane 2 performs
it (law 15).

**Trace.** By hand, not run (`proofs/PASS-3.md:394`). Asha may see the
part "raw" of lane 1 and releases it, so that a reaction copies
summaries into lane 2. Later she loses see on raw. A: a fault in the
runner writes across lanes, and no gate and no second run can tell. B:
lane 2's gate cannot end the release when her see ends, and the reaction
goes on carrying raw out. C: a worker that someone who sees raw lent see
to reads the intent, and writes into lane 2 under its own right there.
When that see ends the worker's lend falls, in lane 1's own gate.

**Options.**

- **A.** At once, with no worker. Law 58 gains one more thing believed
  and not checked: the core's runner.
- **B.** A gate checks something, but not what law 45 asks.
- **C.** It waits for a worker, as a write out to the network already
  does. A chain of causes ends at the lane's edge. Law 45 loses the
  words "to another lane".

**Recommended.** C: only C keeps laws 3 and 45 whole with nothing new
believed. `PASS-3.md` recommended A, for counting a chain across lanes;
reactions outside can already get round that count. A wins if a write
across lanes must land in the same turn.

**Waits.** No stored reaction runs before the interpreters are merged,
so this one can be left open: run 3 keeps the Lean on B, marked.
**Tests.** 5, 10, 12 (every option took as given that the runner carries
the write over), 13.
**Ledger.** K025; K057, K196, K216.

### Q8. Eight lines of LAWS.md that differ from what you were shown

**Asked.** Each mend follows from your words or from the page itself.
**Yes to all**, or name the numbers to stop.

| # | Where | The mend | Ground | Ledger |
|---|---|---|---|---|
| 1 | Law 58 | "and no gate can check them" goes | Never put to you, and not true of "only a door appends" | K006; K112 |
| 2 | Section L | "Law 58's bound … is the only thing that closes that" goes | The page says the opposite at its line 519 | K010 |
| 3 | Section K | The 7 October line "each lane holds its own copy" moves to "Changed" | Answer 11 | K009 |
| 4 | Law 9 | The policy's list gains the longest chain of lends, who may make a lane, the pace of making lanes | Laws 44, 55 | K013; K049, K075 |
| 5 | Law 5 | "Four things" becomes five: the sign-in outcome | Law 31 | K050; K162 |
| 6 | Section K, 2 December | Gains: a lane an agent makes is a draft, and for now a draft is never taken over | Dropped from what was put at P12. A ruling on use; no code holds it | K004; K008, K052 |
| 7 | Law 40 | An agent's refused act is also read by the person who answers for the agent | Law 43. The machine does it already | K093; K206 |
| 8 | The opening | "He answered all of it" becomes: fifteen answered; P1, P4, P8, P13 stated and not stopped | The record | K015 |

**Trace.** Only line 7 changes who reads something. By hand, not run:
scout writes for Asha and is refused for a limit. As law 40 is written,
scout and the lane's owners read the refusal and Asha does not, though
the count is hers.

**Options.** Yes: the page says what you were shown. A line stopped
keeps its words; line 7 stopped means the machine changes.

**Recommended.** Yes to all. Line 7 is the one to look at: it widens "and
by nobody else".

**Waits.** Nothing in run 3, which writes no law.
**Tests.** 15 for each, against `R2/check-laws-v3.md`; 1 for line 6; 9
for line 7.
**Ledger.** K004, K006, K009, K010, K013, K015, K050, K093; K008, K049,
K052, K075, K112, K162, K206.

### Q9. The bytes of an act id (a door that opens one way)

**Asked.** The act id is 16 bytes: one hash of the sender, the lane and a
value she picks. Her pick rides beside it on the record. The lane is not
written inside the id. The digest kept beside it covers what she sent,
without the door's stamps. **Yes**, or name the part to turn.

**Trace.** By hand, not run on built code (`R2/shapes.md:746`). Mallory
learns one of Asha's ids from a citation and sends an act under it. The
gate makes the hash again from Mallory's own name, gets another id, and
refuses; Asha's id stays hers. Second: Asha's send times out and her
tool sends the same act through another door. The digest leaves the
door's stamps out, so it is the same act, and she is answered with the
first verdict.

**Options.**

- **How it is made.** Two halves in the clear show the sender wherever
  the id is cited, against law 54. One hash shows nothing.
- **How long.** 16 bytes: a second sender and pick for one id takes
  about 2^122 tries. 32 bytes doubles every id in every row, for good.
- **The lane.** Inside: up to 256 characters ride in every citation.
  Outside: whoever reads by id passes the lane beside it.

**Recommended.** As asked. Law 54 forces the hash. 32 bytes wins if ids
must hold with a margin against attacks nobody can mount today.

**Waits.** Brief A, in run 4; nothing in run 3.
**Tests.** 6, 9, 14 (a resend through another door).
**Ledger.** K043, K058; K051, K109, K163.

### Q10. The signature (a door that opens one way)

**Asked.** Where signatures are on: the signature rides beside the act
on the record, as the door's stamps do, and says which key. It signs the
digest of Q9. The scheme is a value of the key, and the first edition
ships one scheme. **Yes**, or turn a part.

**Trace.** By hand, not run. Asha owns in the base and keeps her key in
her phone's secure chip, which signs in one scheme only. One scheme
fixed for good, and not that one: she keeps a second key in a file, and
a stolen laptop is her voice. The scheme as a value of the key: a later
rules edition adds her phone's, and her old signatures stay checkable
(law 6).

**Options.**

- **Beside the act, the scheme named by the key.** Every scheme ever
  shipped is checked for good.
- **Beside the act, one scheme for good.** It fixes which devices can
  hold a key.
- **A field of the act.** A signature cannot cover the field that holds
  it, so Q9's digest needs an exception.

**Recommended.** The first. `shapes.md` recommends "beside the act" and
names Ed25519 "since the JDK has it", which is the code's reason. The
scheme as a value of the key is this session's addition. One scheme for
good wins if keys are only ever files.

**Waits.** Brief A, in run 4.
**Tests.** 6, 2 (a key in a file, on a hardware key, in a phone), 13,
14.
**Ledger.** K036.

### Q11. Six more stored forms

**Asked.** Each row is a form kept for good. **Yes to all**, or name a
row.

| # | The form | Recommended | What the other costs | Ledger |
|---|---|---|---|---|
| 1 | A row's three states (law 38) | A slot that says `hide` or `inherit` | "No value means hide": a tool that drops a value hides a row by accident. Two reserved values: two values nobody can ever write | K035 |
| 2 | What a base point counts; a writer learns the point she was judged at | The base's taken acts that changed the policy or a person's record | Every arrival: from two of her acts she learns how many acts the base got, refused ones too. As recommended she still learns how many people and keys were added | K038; K200 |
| 3 | The owner state | Seats, timer, signatures, and how voices are counted, as a value; today's value is weights against T | Seats and T alone: "founders and investors must each agree" (parked, section L) would need a second kind of state | K040 |
| 4 | A permission | Two ids: given from, and lent from | One id and a mark: if a group ever lends, who gave and whose right it hangs on differ, and one id cannot say both | K041 |
| 5 | Three November rulings that no law names | They stand and section K names them: a permission for one exact act; everyone as a holder. "Changed in place" is read as an end and a new permission (law 26) | A change in place needs an item that changes after it starts, which the machine does not have | K055; K166, K174 |
| 6 | The number of the act's list of fields | 1, made again: no act has been kept for good yet (`NOW.md`) | 2, with 1 still read: a reader kept for good for acts nobody keeps | K045 |

**Trace.** By hand, not run. Row 1: a tool sends a row and loses its
value on the way. Under "no value means hide", the row below disappears
for every reader; under the slot, the act is refused with a word. Row 3:
two founders and two investors want both groups to agree. No single T
says it; with counting as a value, a later value does.

**Options.** Yes: briefs A and H are written to these in run 4. After
the first kept act a form changes only by a new list of fields, with the
old one read for good.

**Recommended.** Yes to all. Row 6 turns to 2 if anything written so far
is to be read by the new store.

**Waits.** Briefs A and H, in run 4. In run 3 only K220 needs row 3.
**Tests.** 6 for each; 2 for rows 3 and 4; 8 for row 1; 15 for row 5.
**Ledger.** K035, K038, K040, K041, K045, K055; K166, K174, K200.

---

## What does not come to him

Ids only; the ledger's note has the ground. A row in brackets repeats the
one before it.

### Faults, to run 3

**Forced by two or more laws together.** He can stop any.

- K017 (K190): forced by 21, 58, as this session reads "her time has run
  out". The gate adds the door's two distances to the timer's set time,
  and a verdict then reads them from the base's policy. It was P16, with
  three options; the Lean has the law as written.
- K018 (K201): forced by 7, 21. An act that starts and ends nothing is
  refused.
- K019: forced by 49. Depth and size are checked first.
- K021 (K182, K220): forced by 20, 21, answer 12. What a closed lane
  takes.
- K022 (K073): forced by 22, 24, 25, 28. A hand is a permission on a
  piece of the policy.
- K023 (K168, K194): forced by 2, 54. A refused act uses up its id.
- K028 (K069): forced by 13, 39. What a replacing write supersedes is
  worked out at read.
- K030 (K198): forced by 2, 4, 6. A gate that lacks an edition stops and
  does not refuse.
- K032 (K224): forced by 21, 26. A challenge is against one ownership.
- K033; K155 (K156, K157); K158 (K159, K160): forced by 49. Ceilings on
  rule slots and seats, numbers in the base's policy.
- K053 (K164): forced by 23, 54, 55. The maker sends the making act.
- K066: forced by 17, 32, 33. A making act is signed when the lane is
  born with signatures on.
- K083: forced by 13, 39, answer 3. The default on a stale write is a
  value, not a floor.
- K086 (K131): forced by 16, 18. No owner without a key where signatures
  are on.
- K187: forced by 21. A challenge sent with the timer off: her clock
  starts at the later of the challenge and the switch-on. The other mend
  is to refuse a challenge while the timer is off.
- K205: forced by 36, 40, 43. A writer who cannot see a part learns her
  own count there.
- K225: forced by 2, 4. One order of checks, so a refusal has one name.
- K242: forced by 54. The machine's page names a fourth thing, the
  record of ids.

**Against one clear law.** K061, K079 (K120, K126), K080 (K119, K127),
K081 (K071, K118, K128), K087, K088, K090 (K135), K100, K117 (K124),
K121 (K125), K122 (K123), K129, K130, K132, K133, K134, K136, K137, K138,
K139, K140, K141, K142, K143, K144, K145, K146, K152 (K154), K172,
K175, K177, K180, K183, K185, K192, K207, K208, K209, K211, K212, K213,
K214, K217, K222, K223, K227, K229, K231, K232, K233, K234, K235, K236,
K237, K238, K239, K240, K247.

**Waiting on a question.** K033 and K152 on Q1. K079 on Q1 and Q5. K134,
K211 and K233 on Q2. K137 and K146 on Q4. K231 on Q6.

### Choices that became data

K016 (K068, K113, K191), K027 (K065, K215), K063 (K179), K077 (K150,
K197), K085 (K176), K092 (K203), K189, K204, K218 (K228), K226.

### Left for later

K024 (K039, K193), K029 (K060), K042, K044, K054 (K165), K059, K062,
K067, K089, K091, K094, K095, K096, K097, K098, K101, K102, K103, K104,
K105, K106, K107, K108, K111, K115, K149, K151, K169, K170 (K076), K202,
K219, K230, K241, K243, K244, K248.

Nothing left to do: K014, K046, K056, K072 (K147), K074, K114, K116,
K148, K161, K173, K186, K195, K246.

Four of the later ones are his to do and not to decide: K241 (the six
branches are not merged), K243 (the secret for deploy), K244 (a fix by
sudo for agy's auto mode), K248 (briefs A and H wait for gate 2).

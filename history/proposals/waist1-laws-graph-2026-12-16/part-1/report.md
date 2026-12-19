# Report: the laws of Waist 1 as a graph, part 1

16 December 2026, one session, in two sittings of work. The graph was first
made from commit `4e46799f`, with the laws at their fifth pass. It was made
again the same day from commit `9926fde6`, with the laws at their **sixth
pass**, after Sid's third sitting. This page is of the second making.
Section 1 says what the sixth pass changed; sections 2 to 5 are the whole
graph as it now stands.

The graph is `graph.mira.jsonld`. It is made by

    python3 -I make/build.py --repo /mnt/data/projects/research/softland/waist1-laws-graph/softland-at-9926fde6

from a clean checkout of `9926fde6`. Its `made_from` says the commit, the
pass (`laws_pass: sixth`), that no source differs from the commit, and that
the core it read is the frozen edition 3. The 48 source files are hashed
there. MIRA's schema is the fetch at `54530df6`. Nothing outside this folder
was written, and nothing was committed.

**Do not make it again from `main` as `main` stands.** `main` is four
commits past `9926fde6`, and they change the core and five files of
statements for edition 4 while `LawsCheck.lean` still lists edition 3's
results. The script now checks this (check 16) and says so in `checks.txt`.

## 1. The sixth pass: what changed in the graph

### Counts, before and after

| | Fifth pass (`4e46799f`) | Sixth pass (`9926fde6`) |
|---|---|---|
| Nodes | 612 | 653 |
| Ties | 1,747 | 1,903 |
| Stated by a source | 1,277 | 1,361 |
| Drawn by this session | 470 | 542 |

| Kind | Before | After | What moved |
|---|---|---|---|
| Word | 70 | 82 | his 5 answers and 7 lines of the third sitting |
| AskedQuestion | 17 | 28 | the 11 questions of the third sitting, now put and answered |
| OpenQuestion | 31 | 25 | those 11 leave; 6 lines that the sitting put off come in; 1 line is no longer a question |
| Scenario | 58 | 67 | 9 new, 1 written again |
| Finding | 91 | 97 | 4 breaks from the review of brief A's build, 1 ledger row, 1 line of the laws |
| CoreRequest | 27 | 32 | 5 lines that the sitting's answers ask of the core's next edition |
| Study, Protocol, SourceDocument | 34 | 38 | the third sitting; the review of brief A's build and its method; one more file |
| Law, Statement, Want, Build, the rest | 284 | 284 | none added or removed |

One node is gone: the open line "the number of tasks", which the page now
gives as set (32, `3rd C1`). The eleven questions keep their ids
(`w1:q-sitting3-01` to `11`) and change kind.

### What I read again

- The whole change to `proofs/LAWS.md` between the two commits, and the
  page at its sixth pass: the eleven changed laws, sections K and L, and
  its last section.
- `run-5/sitting-3-answers.md`, whole. `run-5/START-sitting-3.md`, its
  table of questions.
- In `run-4/night/act-door-review.md`: "What comes to Sid" and the breaks
  B1, B2 and B3, which the sitting's answers retell.
- In `run-3/ledger.md`: rows K318, K321, K337, K339, K341, K345, K348.
- In `findings/histories.md`: X40, X41, X45, X48, X52, X54, X56, X57.
- In `3-statements.md`: the entries of the 41 statements of section 1's
  last part, and of 15 they lean on.
- The change to `NOW.md`. The first lines of `run-5/red-report.md`,
  `cause-map.md` and `later.md`, to name what comes next.
- Every drawn tie and scenario of the fifth-pass graph that has one of the
  eleven changed laws at an end: 55 ties and 19 scenarios, each against the
  law's new text.

### What is read from the page by the script

- **The table of the third sitting** and its ten tags on the laws
  (`3rd A`, `3rd B`, `3rd line n`). Each row is a Word with his words, the
  questions it took up, and what `sitting-3-answers.md` says of it. 12 ties
  from these Words to laws are stated by the page.
- **Which laws the pass changed**: the ones that carry a tag of the pass,
  or a forced line that the pass's own section lists. It finds 16, 20, 23,
  24, 31, 39, 47, 49, 53, 56 and 57, which is the list `NOW.md` gives
  (check 15).
- **The eleven questions**, each with the answer or line that took it up
  and the laws the table gives that answer.
- **Section L's "Later" lines**, as points put off with a time they are due
  by.
- **The lines for the core's fourth edition** in the sitting's answers,
  each tied to the laws of the answer it names.
- **`laws_pass`**, from the page's opening paragraph.

### What I judged

**A class of backing for a "3rd line".** The page says of these seven lines
that each was put to him with no choice to make, and that he let each
stand. For each it has a word of his ("okk", "yessss"), and he asked back on
four. I gave them a class of their own, "stated to him on its own; he let
it stand, in words". It sits below his earlier ruling and above a list
approved whole. His three answers (`3rd A`, `B`, `C`) are "his decision".
No law's firmest backing moves by this; law 23's rises to "his decision"
through `3rd B`.

**Ties between laws: 11 added, 1 changed.** All drawn, each with its lines.

| Law | Tie | Why |
|---|---|---|
| 16 | law 23 **is an exception to it** (was: "is needed by it") | the page's own word: the first owner "is the one exception" |
| 56 | law 23 is an exception to it | her first key comes at deploy, not by signing in |
| 31 | law 23 is an exception to it | an act sent at deploy names the deploy in place of a verifier |
| 23 | law 32 is needed by it | her first key is unsigned "as any first key is (law 32)", the rest signed |
| 54 | law 53 carves out of it | inside what a voice agrees to, an item is named by its place, not its id |
| 20 | law 53 forces it | a voice lands before its act and is kept as a digest, so a closed lane takes any voice |
| 20 | law 25 forces it | a narrowing only takes away; the page lists it as forced |
| 31 | law 60 forces it | "the id of who signed in": for an agent's act no person is in the outcome |
| 57 | laws 60 and 55 force it | "one person's record": whose agents are hers and her right to make lanes sit there |
| 47 | law 60 is needed by it | the writer of an agent's bytes is the person whose agent it is |
| 6 | law 49 is needed by it | a ceiling is never lowered while an edition that took more is read |

The script also reads eight new "its text names" ties from the laws' own
words (23 to 31 and 32, 31 to 23, 47 to 60, 56 to 23, 57 to 55, 56 and 60).
One stated tie left: section L's open line on whose count no longer names
law 47.

**Scenarios: one written again, nine new.**

| Scenario | Wanted | Laws | Grounded in |
|---|---|---|---|
| An agent uploads bytes on a lend: its own person is their writer (written again; was "not judged") | yes: `3rd A`, "person" | 47, 60 make it possible; law 43 no longer does | ledger K318 |
| The first owner sends the base's first acts herself, at deploy | yes: `3rd B`, "road b" | 23, 16, 56 | the page: not so on the frozen core |
| The deploy's sign-in outcome is used again | no | 23, 31 stop it | proposed |
| A right to give opens a part to everyone | no: his option b; `3rd line 7` | 24 stops it | the review: so on brief A's build |
| An owner gives see on a part to everyone | yes: `3rd line 7` | 24, 28 | X45; not so on the frozen core |
| Free content rides in `:based-on` | no: `3rd line 2`, "yessss" | 39 stops it | the review, B2 |
| One thing holds the door for seconds | no: `3rd line 3` | 49 stops it | the review, B3 |
| One refusal ends every voice given for an act | no: Q13; `3rd line 4` | 53 stops it | the review, B1 |
| A closed lane still takes what only takes away | yes: call 8 | 20, 19 | ledger K321 |
| A voice lands in a closed lane | yes: `3rd line 6`, "okk" | 20, 53 | not so on the frozen core |

Two existing scenarios gained a line: "someone acts as `:system`" now has
S58 beside it, and "a lost key locks her out" notes the spare key that the
deploy tool makes by default.

**The questions.** For five of the eleven I kept or drew a law that the
question was put about and the table does not name (question 2: law 5; 4:
law 54; 6: laws 9, 49, 50; 8: law 53; 11: law 43). Four drawn ties went,
since the answer did not bear them out (laws 3 and 4 on question 9, law 25
on 10, law 28 on 5). One line for the next edition, the deploy stamp as a
lock that closes once, names no answer of the table; I drew laws 23 and 31
for it.

### The 41 approved statements with no law

Each now has one of two things, as asked. 17 have a law; 24 have a reason
in `no_law`. Every reading is mine, with the lines it rests on.

**A law that serves it (14 statements, 17 ties).**

| Statement | Law | In short |
|---|---|---|
| S3 the few maintain the ground | 22 | a change to the policy takes T of the base's owners, or a hand |
| S4 everyone else builds on it | 55 | by default any person who has signed in may make a lane |
| S6 code as data | 12 | stored code run by one interpreter; lock 1's compiler in the base |
| S8 permissions, defined inside | 59, 24 | standing is read from the ids an act names; a permission comes from a holder |
| S36 build on another's layer | 37 | a read through layers, served at every hop |
| S47 a change can be undone | 1 | its entry: the machinery owes that an undo can be built |
| S54 asking gives no standing | 24 | its entry names S29, law 24's tag, as the nearest |
| S58 nothing inside sends as `:system` | 23 | `:system` is only the name the software writes under |
| S62 only an owner writes settings | 52 | the default of law 52, with no rule behind it |
| S64 a read walks the stack | 37 | layers are put together at read; the order is F5's |
| S67 a delete is a retract | 1, 38 | nothing is erased; hide is a state of the row |
| S68 the base can be added to | 28, 20 | owners write on every part; the base never closes |
| S75 a layer can stay at a point | 37 | a read at a past point |
| S76 an old act under its own rules | 6 | the store's means for S66 |

**A law that turns or bounds it, and none that serves it (3 statements).**
S10: law 23 turns it (`:system` holds nothing; the base's owners do). S39:
law 23 bounds it (the name stays; it writes no fact, and at deploy sends
nothing). S65: law 9 turns it (the software decides by the policy, as data).
Two of the fourteen above also have a law against a part of them: law 9 is
an exception to S75 (nobody stays behind on the policy, S25), and law 5
turns S76's first half (the rules edition is the door's stamp, not the
act's version).

**A reason why no law of Waist 1 carries it (24 statements).**

| Kind | Statements | The reason |
|---|---|---|
| a gap | S14 to S23, S51, S52, S53, S56 | the road of asks is new building (X54's position): the store has no act that is an ask or a reply, and no law speaks of one |
| a gap | S27 | no law says how a person's thing becomes the base's; taking over a draft is put off (law 55) |
| outside waist 1 | S1 | that everyone has the ground is a give to everyone and a default of the making act, both data of the base (Waist 2) |
| outside waist 1 | S5, S41, S42 | examples by D3: the bigger vision; one deployment |
| outside waist 1 | S7 | who makes a tool is nothing the compiled code holds |
| held by its three | S9, S11 | each is three statements and nothing more, by its own entry; six stated ties now say so |
| struck | S38 | not carried (D3) |
| not settled | F3 | see section 5, point 1 |

S1 and S22 have a reason and also a law that pulls against them: by law 25
an agent only borrows, so what "everyone" holds an agent does not hold
until it is lent to (X45, where the page says it is his to say).

In all: 48 of the 81 now have a law that serves them or that they stand
behind; 11 more have only a law that turns, retires, bounds or pulls
against them; 24 have a reason; S1 and S22 are in both of the last two.
None is left with neither (check 8). On the canvas, 19 of the 41 gain a
section through their law. 22 stay without one, each with its `no_law`.

### The other three asks

- **`humanize`.** A name is now split after a one-letter word too, and "I"
  and the number "T" keep their capital. 17 titles that a name cannot carry
  (a possessive, a comma, `:replaces`, `:based-on`, `:system`) are in
  `make/judgment/statement-titles.txt`. 41 titles changed; I read all 121.
- **`made_from.laws_pass`** is "sixth". The graph's `title` says the pass.
- **Edition 4** is not folded in. Section 5 says what comes next.

### What changes for `part-2/make/view.py`

No field in the list I was given is renamed or removed, and every one is
present on every node of its kind (checked by script). What is new:

- **Values.** `backing` on a Word: "stated to him on its own; he let it
  stand, in words". `finding_kind`: "a review of a build", with a new `on`
  for brief A's build as reviewed. `state` on a question: "answered at the
  third sitting", "put to him at the third sitting as a line with no choice
  to make; he let it stand", "put off: due before a second person".
- **Senses.** "says this law already holds it", "already answers it",
  "leaves it for later", "found on the build by its review", "not so on the
  frozen core", "is one of its three", "names the answer that changed this
  law", "is a line for this law".
- **A shape of tie.** Want `supports` Want, six times.
- **Fields added.** On a Want: `no_law`, `no_law_kind`, `no_law_at`. On a
  Law: `changed_in_the_last_pass`, `lean.law_changed_after_its_statements`.
  On a Scenario: `standing.not_so_on_the_frozen_core`,
  `standing.shown_on_a_build_as_reviewed`. On a section:
  `rollup.laws_changed_in_the_last_pass`. On a Statement: `title_from`. In
  `made_from`: `laws_pass`, `core_edition`, `core_is_that_edition`.
- **Status lines.** A law's can end "· changed in the sixth pass, after its
  statements". A scenario's can hold "· not yet so on the frozen core" or
  "· happened on brief A's build as reviewed".

### `ontology.md`

It needed changes, and has them. What changed is marked "(sixth pass)" or
says so: the class of backing; `no_law`; a law changed after it was checked;
the open point that is put off; the tie between two approved statements;
and the numbers.

## 2. Counts

**653 nodes and 1,903 ties.** The file holds 18 more items that are not part
of the graph: 13 schemas for the grown kinds, 2 for the grown relations, and 3
authors (Sid, sessions, this session).

| Layer | Kind (MIRA's kind) | Nodes | What they are |
|---|---|---|---|
| why | Want (Claim) | 81 | every S and F statement of `3-statements.md` |
| why | Word (Evidence) | 82 | 16 Q, 15 answers, 11 locks, 8 calls, 7 lines and 5 answers of the third sitting, 5 entries of 26 to 28 November, 5 dated rulings, 3 D, 3 R, the final pass, the two lists, the stated lines |
| why | AskedQuestion (Question) | 28 | P1 to P18 of the third pass; the eleven of the third sitting |
| why | OpenQuestion (Question) | 25 | section L: 19 lines not decided, 6 put off |
| law | Law (Claim) | 59 | 1 to 60; law 10 was removed and has no node |
| law | SectionQuestion (Question) | 13 | sections A to J, and the theorems S, T, U |
| Lean | Statement (Claim) | 121 | every `Prop` of `Machine/Laws/*.lean` |
| Lean | CoreRequest (Request) | 32 | 27 lines of `next-edition.md` (23 open, 4 closed before the freeze); 5 from the third sitting |
| Lean, code, product | Finding (Evidence) | 97 | 20 statements found weak, 19 histories X40 to X58, 9 rows of statements proved false, 8 sentences of the harness, 7 faults of the core, 7 ledger rows, 6 traces by hand, 4 lines of the laws, 4 seams of the machine page, 4 red guards, 4 breaks from the review of a build, 3 review findings, 1 point a law leaves open, 1 planned attack |
| code | Build (Entity) | 8 | A to H |
| product | Scenario (Claim) | 67 | 43 not wanted, 19 wanted, 5 not judged; 21 with no finding, marked proposed |
| method | Study 17, Protocol 7, CoreEdition 1, StoreAsBuilt 1, SourceDocument 14 | 40 | sittings and runs, how each check is made, what findings were shown on, the files |

| Relation | All | The source states it | Drawn by this session |
|---|---|---|---|
| supports | 532 | 322 | 210 |
| states (grown) | 341 | 335 | 6 |
| opposes | 206 | 74 | 132 |
| sourceDocument | 179 | 179 | 0 |
| grounds | 171 | 0 | 171 |
| addresses | 154 | 138 | 16 |
| implements (grown) | 80 | 75 | 5 |
| textRefersToNode | 76 | 76 | 0 |
| request_target | 72 | 70 | 2 |
| observationBase | 48 | 48 | 0 |
| request_for | 32 | 32 | 0 |
| follows | 9 | 9 | 0 |
| used | 3 | 3 | 0 |
| **all** | **1,903** | **1,361** | **542** |

Of the 542 drawn: 171 are "this evidence comes from that sitting or run",
drawn by kind; 82 are between two laws (56 "is needed by it" or "forces it",
26 that pull: "pulls against", "bounds", "carves out of", "is an exception
to"); 119 tie a law to a scenario (71 that stop it, 8 of them with a
condition said, and 48 "makes it possible"); 61 tie a finding to the
scenario it shows or bears against; 43 an approved statement to a law that
serves it; 24 an approved statement to a scenario; 13 a law to an approved
statement it turns, retires, bounds or pulls against; 16 a law to a question;
6 a Lean statement to an approved statement it says directly; 5 a build to a
law its goal asks for; 2 a line for the next edition to a law. Each has a
`sense`, a reason in `content`, and the lines of the source it rests on.

What the graph says of the laws today:

- **Whose word.** 56 laws have a decision of Sid's behind them; for the
  other 3 (1, 2, 37) the firmest is a statement he approved. 7 carry a line
  a session wrote as forced (20, 31, 45, 53, 57, 59, 60).
- **Lean, on core edition 3.** 18 laws stated and proved; 7 proved, but under
  a wider statement that is false on another law's point; 19 stated, not all
  proved; 9 with a statement proved false on the law's own point (17, 20, 40,
  43, 44, 50, 51, 53, 59); 6 not stated (8, 14, 15, 27, 31, 41). These are
  the levels of the fifth pass: no statement has changed.
- **Changed after it was checked.** 11 laws changed in the sixth pass, and
  the statements were last changed before it. 38 of the 121 statements open
  with one of those laws. Each of the 11 keeps its level and says on its
  card that the level is of the law as it stood before. Four of them are at
  "stated and proved" (16, 23, 49, 57).
- **Code.** 53 laws are named by a build's brief, each on a branch, none
  merged; 6 by none (11, 12, 30, 41, 46, 48). No act is kept for good yet.
- **Product.** Of the 43 things not wanted, 8 were shown to happen on the
  store as built, 4 on the frozen core, and 4 on brief A's build as its
  review read it.

## 3. What was checked, and against what

**By the script, on every run** (`make/out/checks.txt`, 16 checks):

1. 59 laws parsed, 1 to 60 without 10. No tag was unreadable.
2. 121 statements parsed. Their status, read from `LawsCheck.lean`, gives 95
   proved, 10 proved false, 16 stuck, which is what `run-4/gate-2.md` prints.
3. The breaker's last round, from `check-neon-3.md`: 74 hold, 20 weak, 15
   settled, 12 not read. Its own summary says 109 read, 20 weak. 20 breaks
   were read and each has a node.
4. The laws no statement opens with (8, 14, 15, 27, 31, 41) agree with
   `run-4/forms.md`, which gives 8, 14, 15, 31, 41 as not stated and 27 as
   stated only in `Statements.lean`.
5. The tables of Sid's words at the end of `LAWS.md` against the tags on the
   laws: they differ in 12 places (section 5, point 6). The sixth pass's
   table and tags agree.
6. Every approved statement has a law beside it or a reason (check 8).
7. Every node and every tie has a place.
8. The pass the page is at, and the laws it changed, against `NOW.md`: they
   agree (check 15). The statements were last changed at `5c1892e0` and the
   page at `78af95c7`: the statements are older.
9. `Core.lean` in the tree read is the frozen edition 3, byte for byte
   (check 16). On `main` today it is not.

**Outside the script, on the file as written:**

- 2,574 items, every id used once; no tie with an end that is not a node.
- 3,159 pointers: every file exists in the clean checkout and every line is
  inside it. 889 of them carry lines cut from the source, and each cut was
  found again at its line.
- 66 quoted strings of Sid's on 60 Words: each found letter for letter in
  the page the node names.
- Two runs one after the other gave the same bytes (sha256 `367704c7…`),
  after each change to the script.
- `tools/mira-to-dg-jsonld.mjs` (node v20) reads the file without failing:
  653 nodes, 1,227 relations. It wrote to a scratch folder; that checkout
  shows no change.
- Every field that `part-2/make/view.py` reads, by the list I was given, is
  present on every node of its kind. I did not run `view.py`.
- The two graphs were compared by script, node by node and tie by tie.
  Section 1's counts and lists are from that.
- Law 21 was walked again (`ontology.md`, section 4): nothing of it moved.
- From the first making, and not run again: the laws each statement's
  comment opens with, against the table in `check-neon-3.md` (109 compared,
  97 the same; in the other 12 the table lists more laws, which the graph
  holds as "also names").

**Not checked:**

- Sid's words against the record. This session had no memtool. A quote is as
  the page gives it (`LAWS.md`, `sitting-2-answers.md`,
  `sitting-3-answers.md`, `3-statements.md`), with the page's line.
- No Lean build was run. A status is what `LawsCheck.lean` says, and its
  count agrees with the last gate's.
- No branch was read. A build's state is what `NOW.md`, `gate-2.md` and
  `V-report.md` say of it. The four findings on brief A's build are of the
  commit its review read (`945f0dda`), not of the branch as it stands.
- Nobody but this session has read the drawn ties. The ties and scenarios of
  the eleven changed laws were read a second time for this making; the rest
  were not.

## 4. What is left out or thin, and why

**Left out.**

- **The proofs.** A proof is a status on its statement, not a node. Which
  lemmas a proof stands on is not read.
- **The older 75 statements** of `Statements.lean`. The brief names
  `Laws/*.lean`. So law 27 shows as not stated, though it is stated there.
- **Law 10, and what section K retired.** A retired line is a node only
  where a law turns an approved statement.
- **Sentences 1, 2 and 10 of the harness.** The pages read do not say what
  each holds. Sentences 3 to 9 and 11 are in.
- **Run 3's 24 causes and the 46 red guards** as nodes. They are about
  edition 2; they sit on the statement (`run3`, 39 statements) and on the
  law (`lean.guards`). 4 guards are nodes because a scenario stands on them.
- **The questions behind the locks** (the FORKs, packet B, the Path-2
  calls). The table names them; they are text on the Word, not nodes.
- **`vision/LOG.md`.** Searched at the first making; no node is made from
  it. The S statements already carry his lines with their ids.
- **Edition 4's guards and its cause map.** Section 5.

**Thin.**

- **The locks carry no words of his.** The table gives a session's line for
  each lock and where it was put to him, not what he typed. 11 locks, the 5
  entries of November, the 5 dated rulings and the stated lines have no
  quote; the other 60 Words do.
- **Five Words of the third sitting and its question 9 stand beside no
  law**, since the page gives them none: 32 tasks, the readers' copy later,
  his yes to brief H's design, a lane's size numbers later. A Word about a
  build has no tie to the build: the ontology has no relation for it.
- **The pasted reply after the table.** The page says the record could not
  yet say who wrote it. One scenario's "not wanted" rests on it (the
  deploy's outcome used again), and says so in `wanted_by`.
- **A scenario's standing takes the whole law.** "Stopped by law 21" reads
  law 21's level, not the level of the one sentence that does the stopping.
  The graph has no node below a law. This bites harder now: nine scenarios
  rest on a sentence that the sixth pass added, which no statement states.
- **"Stated and proved" can say little.** Law 58 is at that level through
  one statement about what the laws assume of a door, which no gate checks.
  The level counts statements; it does not weigh them.
- **"Shown on the store as built" is as old as its page.** Of the 19
  histories, 13 were replayed on the store at `f12eebfb`, 5 were run on M0,
  the Lean model of that store, and 1 was read from the code and not run
  (`on` says which). Nothing here ran them again.
- **`names_data_or_default`** on 19 laws is a search for words ("as data",
  "by default"). It does not say whether the choice really is the user's.
- **21 scenarios are proposed.** No finding shows them; each is read off a
  law's text. Laws 12, 41 and 57 have no scenario at all.
- **Three lines of section L have no law** (how a lane changes its speed, a
  root in the policy, the readers' copy of the base). Three kinds of finding
  (a line of the laws, a review finding, a planned attack) have no study
  behind them.
- **A build is tied to a law by its brief**, not by its code. And the
  harness holds the builds under `Table.v3`, while most statements are
  stated under `Table.v5` (`gate-2.md`): a sentence of the harness that
  passes is not the statement proved of the code.
- **An open line's id is made from its first words.** A line that a later
  pass words again gets a new id, as "the number of tasks" would have.

**What the graph cannot show yet.**

- **Change.** It is one commit. Section 1 compares two makings by a script
  kept in scratch, not by anything in `make/`.
- **Whether a law holds.** A proved statement is a sentence about a frozen
  core; a build is on a branch; no act is kept. The graph says how far each
  has come and never says "held".
- **Whether a mended statement was read again by a breaker.** `MORNING.md`
  names no round after the mends, so `breaker.verdict` is the last round's.
- **Who may choose.** Where a law leaves a choice to those who use
  Softland, the graph has a flag and not the choice, its range or its
  default as things of their own.

## 5. What comes next, what I could not settle, and what needs Sid

**Edition 4, named and not folded in.** At `9926fde6` run 5 had committed
the first step of the core's fourth edition: `Edition4Pairs.lean`, 16 red
guards and one held guard, of which 8 fail on edition 3 by evaluation and 8
by not compiling (`run-5/red-report.md`); and a cause map of 15 causes,
which sends 5 of the 10 false statements to a cause and 5 to their own
statement (`run-5/cause-map.md`). Neither moves a status: the statements
and `LawsCheck.lean` at `9926fde6` are those of edition 3. In the graph the
study "the core's fourth edition" says this much and no more, and five
lines of the sitting's answers are requests for it.

Since `9926fde6`, `main` has four more commits. By their subjects they mend
the core for edition 4, close the map's 15 causes, prove the contract again
and hold a breaker's read of the mended core. I did not read them. When
edition 4 is frozen and its `LawsCheck` is built, three things in `make/`
are of edition 3 and must move with it: the constant `CORE3` in `build.py`,
the entity `core-edition-3` in `studies.txt`, and the numbers of check 3,
which are those `gate-2.md` prints.

**What I could not settle.**

1. **F3.** "An id says its kind (person, agent, run)." By laws 54 and 60 an
   id is an opaque hash, and whose agent a party is is a fact of the base.
   The ruling F3 is taken from (26 to 28 November, entry 2) is in neither
   list of section K. Whether F3 stands, or how an id says its kind beside
   the hash, is not said on the page. It is marked "not settled".
2. **The road of asks** (S14 to S23, S51 to S56; fourteen statements that
   must hold). No law speaks of an ask. X54 calls the road new building.
   Whether any part of it belongs to the compiled code, and so to Waist 1,
   is not said anywhere I read. I marked all fourteen "a gap" and tied
   only S54, which its own entry sets beside S29.
3. **Whether "everyone" leaves agents out** until each is lent to (X45;
   S1, S22). The page that raised it says it is his to say.
4. **Who wrote the reply pasted after the table.** See section 4.

**For Sid to see, and to turn if he reads them otherwise.** None stops
part 2.

5. **The wordings a view will put in front of him.** The 13 questions at the
   top, the 59 short names, the 67 scenarios and 17 statement titles are a
   session's and are marked so. None was shown to him. With the sixth pass:
   nine scenarios, the class of backing for a "3rd line", and the 24
   reasons in `no_law`.
6. **A finding about `LAWS.md`, which I did not change.** Its older tables
   and its tags differ in 12 places. Eleven times a row names a law that
   carries no such tag: call 5 (laws 24 to 28), answer 11 (law 3), Q4
   (law 17), Q5 (laws 40, 43, 55), Q7 (law 45). Once the other way: law 17
   carries Q16 and the Q16 row does not list it. The graph keeps both and
   says where each is from.
7. **Five scenarios have no "wanted" or "not wanted".** No word of his and
   no approved statement says. Three wait on him or on section L: ending a
   sign-in way removes owners; what a new owner will read; whether a give
   from a removed owner stands (X50). Two are costs the laws accept as
   written: a writer who cannot see a part learns its clock moved; one owner
   alone gives see and it cannot be taken back.
8. **How I read the ask** (`ontology.md`, section 1), as at the first
   making: the law is the unit, and to his four questions I added four.

Not for him: the kinds and relations I grew are in a proposal file, his line
of 13 November allows growing, and `ontology.md` section 8 lists every choice
so that it can be turned.

## 6. The files

| File | What it is |
|---|---|
| `ontology.md` | the reading, the mapping, law 21 end to end, the top view, what a view must show |
| `graph.mira.jsonld` | the graph (2.2 MB) |
| `make/build.py` | makes the graph; its header lists every source it reads |
| `make/judgment/*.txt` | eleven small files of judgment, each line pointing into a source by file and anchor words; `wants.txt` and `statement-titles.txt` are new |
| `make/out/checks.txt` | written on every run: the counts, the 16 checks and the notes |
| `report.md` | this page |

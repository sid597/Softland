# Report: the laws of Waist 1 as a graph, part 1

16 December 2026, one session. The graph is `graph.mira.jsonld`, made by
`python3 -I make/build.py` from commit `4e46799f` of this repository (the 45
source files it reads are hashed in the file's `made_from`; none differed from
that commit when it was made, at 17:23). MIRA's schema is the fetch at
`54530df6`. How the graph is to be read is in `ontology.md`. Nothing outside
this folder was written, and nothing was committed.

**The graph is of the laws at their fifth pass.** At 17:27 another session
wrote a sixth pass into `proofs/LAWS.md`, not committed, from Sid's answers at
a third sitting. Section 5 says what that changes and what making the graph
again will take. Do not run `make/build.py` in place before reading it: on
the working tree as it is now the script stops, as it is meant to.

## 1. Counts

**612 nodes and 1,747 ties.** The file holds 18 more items that are not part
of the graph: 13 schemas for the grown kinds, 2 for the grown relations, and 3
authors (Sid, sessions, this session).

| Layer | Kind (MIRA's kind) | Nodes | What they are |
|---|---|---|---|
| why | Want (Claim) | 81 | every S and F statement of `3-statements.md` |
| why | Word (Evidence) | 70 | 16 Q, 15 answers, 11 locks, 8 calls, 5 entries of 26 to 28 November, 5 dated rulings, 3 D, 3 R, the final pass, the two lists, the stated lines |
| why | AskedQuestion (Question) | 17 | P1 to P18 of the third pass |
| why | OpenQuestion (Question) | 31 | 20 lines of section L, 11 questions of sitting 3 |
| law | Law (Claim) | 59 | 1 to 60; law 10 was removed and has no node |
| law | SectionQuestion (Question) | 13 | sections A to J, and the theorems S, T, U |
| Lean | Statement (Claim) | 121 | every `Prop` of `Machine/Laws/*.lean` |
| Lean | CoreRequest (Request) | 27 | lines of `next-edition.md`: 23 open, 4 closed before the freeze |
| Lean, code, product | Finding (Evidence) | 91 | 20 statements found weak, 19 histories X40 to X58, 9 rows of statements proved false, 8 sentences of the harness, 7 faults of the core, 6 ledger rows, 6 traces by hand, 4 seams of the machine page, 4 red guards, 3 lines of the laws, 3 review findings, 1 point a law leaves open, 1 planned attack |
| code | Build (Entity) | 8 | A to H |
| product | Scenario (Claim) | 58 | 38 not wanted, 14 wanted, 6 not judged; 20 with no finding, marked proposed |
| method | Study 15, Protocol 6, CoreEdition 1, StoreAsBuilt 1, SourceDocument 13 | 36 | sittings and runs, how each check is made, what findings were shown on, the files |

| Relation | All | The source states it | Drawn by this session |
|---|---|---|---|
| supports | 472 | 304 | 168 |
| states (grown) | 341 | 335 | 6 |
| opposes | 185 | 74 | 111 |
| sourceDocument | 161 | 161 | 0 |
| grounds | 154 | 0 | 154 |
| addresses | 144 | 118 | 26 |
| implements (grown) | 80 | 75 | 5 |
| textRefersToNode | 68 | 68 | 0 |
| request_target | 62 | 62 | 0 |
| observationBase | 43 | 43 | 0 |
| request_for | 27 | 27 | 0 |
| follows | 7 | 7 | 0 |
| used | 3 | 3 | 0 |
| **all** | **1,747** | **1,277** | **470** |

Of the 470 drawn: 154 are "this evidence comes from that sitting or run",
drawn by kind; 71 are between two laws (49 "is needed by it" or "forces it",
22 that pull: "pulls against", "bounds", "carves out of", "is an exception
to"); 104 tie a law to a scenario (65 "stops it", 8 of them with a
condition said, and 39 "makes it possible"); 52 tie a finding to the scenario
it shows; 26 tie a law to a point it leaves open; 26 an approved statement to
a law it is served by; 20 an approved statement to a scenario; 6 a law to an
approved statement it turns; 6 a Lean statement to an approved statement it
says directly; 5 a build to a law its goal asks for. Each has a `sense`, a
reason in `content`, and the lines of the source it rests on.

What the graph says of the laws today:

- **Whose word.** 55 laws have a decision of Sid's behind them; for the
  other 4 (1, 2, 23, 37) the firmest is a statement he approved. 4 carry a
  line a session wrote as forced (45, 53, 59, 60).
- **Lean, on core edition 3.** 18 laws stated and proved; 7 proved, but under
  a wider statement that is false on another law's point; 19 stated, not all
  proved; 9 with a statement proved false on the law's own point (17, 20, 40,
  43, 44, 50, 51, 53, 59); 6 not stated (8, 14, 15, 27, 31, 41).
- **Code.** 53 laws are named by a build's brief, each on a branch, none
  merged; 6 by none (11, 12, 30, 41, 46, 48). No act is kept for good yet.
- **Product.** Of the 38 things not wanted, 8 were shown to happen on the
  store as built and 4 on the frozen core.

## 2. What was checked, and against what

**By the script, on every run** (`make/out/checks.txt`):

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
   laws: they differ in 12 places (section 4, point 3).
6. Every node and every tie has a place.

**Outside the script, on the file as written:**

- 2,377 items, every id used once; no tie with an end that is not a node.
- 2,455 pointers: every file exists and every line is inside it. 715 of
  them carry lines cut from the source, and each cut was found again at its
  line.
- 52 quoted strings of Sid's on 48 Words: each found letter for letter in
  the page the node names.
- Two runs one after the other gave the same bytes (sha256 `bd9b0dc2…`),
  three times over the session.
- `tools/mira-to-dg-jsonld.mjs` (node v20) reads the file without failing:
  612 nodes, 1,097 relations. It wrote to a scratch folder; that checkout
  shows no change. What it does not yet read is listed in `ontology.md`,
  section 6.
- The laws each statement's comment opens with, against the table in
  `check-neon-3.md`: 109 compared, 97 the same. In the other 12 the table
  lists more laws than the comment opens with; the graph holds those as
  "also names".
- Law 21 was walked end to end against the graph after the last build
  (`ontology.md`, section 4), and section D's card against its rollup.
- The 22 ties that say one law pulls against another were read again, each
  beside the lines it quotes.

**Not checked:**

- Sid's words against the record. This session had no memtool. A quote is as
  the page gives it (`LAWS.md`, `sitting-2-answers.md`, `3-statements.md`,
  packet A's answers), with the page's line.
- No Lean build was run. A status is what `LawsCheck.lean` says, and its
  count agrees with the last gate's.
- No branch was read. A build's state is what `NOW.md`, `gate-2.md` and
  `V-report.md` say of it.
- Nobody but this session has read the drawn ties. The 49 "is needed by it"
  ties and the 104 between laws and scenarios were written with the law's
  text in view and not read a second time.

## 3. What is left out or thin, and why

**Left out.**

- **The proofs.** A proof is a status on its statement, not a node. Which
  lemmas a proof stands on is not read.
- **The older 75 statements** of `Statements.lean`. The brief names
  `Laws/*.lean`. So law 27 shows as not stated, though it is stated there.
- **Law 10, and what section K retired.** A retired line is a node only
  where a law turns an approved statement (6 ties).
- **Sentences 1, 2 and 10 of the harness.** The pages read do not say what
  each holds. Sentences 3 to 9 and 11 are in.
- **Run 3's 24 causes and the 46 red guards** as nodes. They are about
  edition 2; they sit on the statement (`run3`, 39 statements) and on the
  law (`lean.guards`). 4 guards are nodes because a scenario stands on them.
- **The questions behind the locks** (the FORKs, packet B, the Path-2
  calls). The table names them; they are text on the Word, not nodes.
- **`vision/LOG.md`.** Searched; no node is made from it. The S statements
  already carry his lines with their ids, and I did not want a second,
  thinner copy of the vision.

**Thin.**

- **The locks carry no words of his.** The table gives a session's line for
  each lock and where it was put to him, not what he typed. 11 locks, the 5
  entries of November, the 5 dated rulings and the stated lines have no
  quote; the other 48 Words do.
- **A scenario's standing takes the whole law.** "Stopped by law 21" reads
  law 21's level, not the level of the one sentence that does the stopping.
  The graph has no node below a law.
- **"Stated and proved" can say little.** Law 58 is at that level through
  one statement about what the laws assume of a door, which no gate checks.
  The level counts statements; it does not weigh them.
- **"Shown on the store as built" is as old as its page.** Of the 19
  histories, 13 were replayed on the store at `f12eebfb`, 5 were run on M0,
  the Lean model of that store, and 1 was read from the code and not run
  (`on` says which). Nothing here ran them again.
- **`names_data_or_default`** on 19 laws is a search for words ("as data",
  "by default"). It does not say whether the choice really is the user's.
- **47 of the 81 approved statements have no tie to a law.** The graph ties
  one only where a law's tag names it, or where I drew it with a line to
  point to. I did not sort the 47 into "outside this waist" and "missed".
- **20 scenarios are proposed.** No finding shows them; each is read off a
  law's text. Laws 12, 19, 41 and 57 have no scenario at all.
- **Three open lines of section L have no law** (the number of tasks, how a
  lane changes its speed, a root in the policy). Three kinds of finding (a
  line of the laws, a review finding, a planned attack) have no study
  behind them.
- **A build is tied to a law by its brief**, not by its code. And the
  harness holds the builds under `Table.v3`, while most statements are
  stated under `Table.v5` (`gate-2.md`): a sentence of the harness that
  passes is not the statement proved of the code.

**What the graph cannot show yet.**

- **Change.** It is one commit. It cannot say what moved since yesterday;
  two files made a day apart can be compared, and nothing here does that.
- **Whether a law holds.** A proved statement is a sentence about a frozen
  core; a build is on a branch; no act is kept. The graph says how far each
  has come and never says "held".
- **Whether a mended statement was read again by a breaker.** `MORNING.md`
  names no round after the mends, so `breaker.verdict` is the last round's.
- **Who may choose.** Where a law leaves a choice to those who use
  Softland, the graph has a flag and not the choice, its range or its
  default as things of their own.

## 4. What needs Sid

Nothing here stops part 2. These are his to see, and to turn if he reads
them otherwise:

1. **How I read the ask** (`ontology.md`, section 1): the law is the unit,
   and to his four questions I added four (what is open under it, how firm
   the word behind it is, whether it leaves a choice to those who use
   Softland, what is not covered).
2. **The wordings a view will put in front of him.** The 13 questions at
   the top, the 59 short names and the 58 scenarios are a session's and are
   marked so. None was shown to him.
3. **A finding about `LAWS.md`, which I did not change.** Its tables and its
   tags differ in 12 places. Eleven times a row names a law that carries no
   such tag: call 5 (laws 24 to 28), answer 11 (law 3), Q4 (law 17), Q5
   (laws 40, 43, 55), Q7 (law 45). Once the other way: law 17 carries Q16 and
   the Q16 row does not list it. The graph keeps both and says where each is
   from.
4. **Six scenarios have no "wanted" or "not wanted".** No word of his and no
   approved statement says. They are shown as not judged, and nothing in
   the graph needs them answered. Four already wait on him or on section L:
   ending a sign-in way removes owners; what a new owner will read; whose
   bytes an agent uploaded (K318); whether a give from a removed owner
   stands (X50). Two are costs the laws accept as written: a writer who
   cannot see a part learns its clock moved; one owner alone gives see and
   it cannot be taken back. The sixth pass answers K318 (section 5), so
   five are left once the graph is made again.

Not for him: the kinds and relations I grew are in a proposal file, his line
of 13 November allows growing, and `ontology.md` section 8 lists every choice
so that it can be turned.

## 5. The laws page moved while this was made

The graph was last made at 17:23 from commit `4e46799f`, where `LAWS.md` is at
its fifth pass. At 17:26 and 17:27 another session wrote
`run-5/sitting-3-answers.md` and a sixth pass into `proofs/LAWS.md`. Neither
is committed. I changed neither, and I did not make the graph again from
them: a graph should be of a state that a commit holds, and that page may
still be moving.

What the sixth pass changes, read from the working tree:

- The text of eleven laws: 16, 20, 23, 24, 31, 39, 47, 49, 53, 56, 57.
- A new table, "The sixth pass, 16 December", of twelve rows with his words:
  `3rd A`, `3rd B`, `3rd C1` to `C3`, and `3rd line 1` to `7`. Ten tags on the
  laws name them.
- K318 is answered (`3rd A`: the writer of bytes an agent uploads is the
  person whose agent it is). The eleven questions the graph holds as waiting
  for sitting 3 are answered.

To see what making it again takes, I ran a copy of `make/` in a scratch
folder against the working tree. Nothing in this folder was touched by that.

1. **The script stops, on one anchor.** `scenarios.txt:385` points to law
   47's words "uploaded is the person at the root of its lend", which the
   sixth pass replaced. The reading that line holds is now false, so
   stopping is right: the scenario "whose bytes an agent uploaded" has to be
   written again from `3rd A`, as judged and no longer open.
2. **With that one line mended in the scratch copy, the script runs.** It
   gives 612 nodes and 1,754 ties, and its `made_from` says
   `sources_changed_since_that_commit: M proofs/LAWS.md`. Every other
   anchor into `LAWS.md` still holds, though lines moved.
3. **Ten tags are not read** and are listed by check 2: `3rd A` on law 47,
   `3rd B` on 16, 23, 31 and 56, `3rd line 2, 3, 4, 6, 7` on 39, 49, 53, 20
   and 24. The script reads the tables of the second to fifth pass; it needs
   the sixth's, which has the same form, and a class of backing for a
   "3rd line" (a line put to him with no choice to make, which he let stand).
4. **The eleven open questions of sitting 3** are read from
   `START-sitting-3.md`, which still says they wait. They should become
   questions that were put and answered, read from `sitting-3-answers.md`.
5. **The eleven changed laws** need their ties and scenarios read once more
   against the new text (law 20: a closed lane takes any voice; law 23: the
   first owner sends the base's first acts herself; law 24: giving to
   everyone).

This is a bounded piece of work, and it is best done once the sixth pass is
committed. The session that made this graph can be sent it as a follow-up.

## 6. The files

| File | What it is |
|---|---|
| `ontology.md` | the reading, the mapping, law 21 end to end, the top view, what a view must show |
| `graph.mira.jsonld` | the graph (2.0 MB) |
| `make/build.py` | makes the graph; its header lists every source it reads |
| `make/judgment/*.txt` | nine small files of judgment, each line pointing into a source by file and anchor words |
| `make/out/checks.txt` | written on every run: the counts and the checks |
| `report.md` | this page |

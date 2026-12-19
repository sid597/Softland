# The laws of Waist 1 as a graph: what it shows, and how it sits in MIRA

Part 1, 16 December 2026, one session. Beside this page: `graph.mira.jsonld`
(the graph), `make/` (how it is made again), `report.md` (counts, checks,
what is thin, what needs Sid). Every choice on this page is a session's, and
section 8 lists them so that each can be turned.

The graph is of the laws at their sixth pass, at commit `9926fde6`. It was
first made at the fifth pass (`4e46799f`) and made again the same day after
the third sitting; `report.md`, section 1, says what that changed. What
changed on this page with it is marked "(sixth pass)" or says so.

## 1. How I read the ask

Sid's words: "a visual and a way to see this laws or the ontology part to lean
part better ... why do we want this law, which other part does it support or
what it opposes, is this law veriefied, if its build then what malicious
product side things that we want or don't want become possible etc. etc."

I read it as one need with four faces. `LAWS.md` is a list. A law's reason is
in a tag at its end, its checks are in Lean files and run reports, its code is
on branches, and what it protects a person from is in findings pages written
before the laws existed. So today a law cannot be judged without opening six
files, and nobody can see at a glance where the weak places are. He wants to
stand on one law and see everything that bears on it, and to stand back and
see where the whole is thin.

So the unit is the law, and the graph must answer, for any law:

1. **Why do we want it?** What question it answers, and whose words stand
   behind it, with how firmly (he chose it; he approved a list it was on; it
   was stated and he did not stop it; a session forced it).
2. **What does it hold up, and what does it pull against?** Among the other
   laws, and among what he approved as wanted.
3. **Is it verified, and how far?** Stated in Lean or not; each statement
   proved, proved false or stuck; a statement found weak by a breaker; a
   fault of the core found under it; a build that holds it or none. Four
   different things carry a status here (the law, the Lean statement, the
   core's edition, the code) and the graph keeps them apart.
4. **What becomes possible, for a person and for a bad actor?** Wanted or
   not, stopped or made possible by the law, and whether it still happens
   today on the store on `main` or on the frozen core.

His "etc. etc." I took as leave to add what a reader of the laws also needs.
I added four, each cheap to read from the sources:

5. **What is still open under it?** Section L's undecided lines, what the
   third sitting put off with a time it is due by, and the lines the core's
   next edition still owes this law.
6. **How firm is the word behind it?** Not only who, but in what way it
   reached him (question 1's "how firmly", made a thing one can sort by).
7. **Does it leave a choice to those who use Softland?** A flag where the
   law's text names a default or data. Read by a word search only: thin.
8. **What is not covered?** Laws no statement states, laws no build names,
   approved statements no law serves, laws with no scenario. The holes are
   an answer too.

What I did not take the ask to be: a new reading of the laws, a judgment of
whether a law is right, or a design of the canvas. Where the literal ask and
the intent could differ: he said "the ontology part to lean part". I took in
the code and the product side as well, because his own list goes there ("if
its build then what malicious product side things").

## 2. MIRA as it stands

From `mira.yaml` at `54530df6`, with PROV and the discourse-graph base under it.

| Kind | What MIRA means by it | What it lacks here |
|---|---|---|
| Question | An unknown we want to make known | Nothing. It carries the section's question, a question put to Sid, and a point not decided |
| Claim | An atomic assertion that proposes to answer a question | It cannot tell a law from the Lean sentence that restates it, from a statement of what is wanted, or from a thing that can happen in the product. All four are claims, and a status belongs to one of them |
| Evidence | One observation from one application of a method | It does not say what the observation was made on. A finding about the store of 9 December and one about the frozen core must never be read as one |
| Study | An activity that produces evidence | Nothing. A sitting with Sid and a run of the provers are both studies |
| Protocol | The method a study follows | Nothing. How a check is made is how far it can be trusted |
| Request | A unit of work someone can pick up | Nothing. A line of what the core still needs is one |
| SourceDocument, Entity | A document; a thing (PROV) | Nothing. A build and an edition of the core are entities |

| Relation | From, to | What it lacks here |
|---|---|---|
| supports, opposes | Claim or Evidence, to Claim | One word each for many senses. "Lock 4 supports law 21" (his word stands behind it), "law 58 supports law 21" (21 needs it) and "law 21 supports a scenario" (it makes the thing possible) are three readings. And between two laws "opposes" must not mean "contradicts": the laws were swept for contradictions |
| addresses | Claim to Question | Fits: a law answers a question, or leaves it open |
| grounds, follows | Study to Evidence; Study to Protocol | Fit |
| request_target, request_for | Request to Claim; Request to Study | Fit |
| observationBase, sourceDocument | Evidence to Entity; to SourceDocument | Fit |
| used, generated (PROV) | Activity to Entity | Fit |
| textRefersToNode (dg base) | a text to a node | Fits "this law's text names that law" |
| (none) | Claim to Claim, other than supports and opposes | A Lean sentence that says a law again neither supports nor opposes it |
| (none) | Entity to Claim | Nothing ties a build to the law it is built to hold |

## 3. The mapping

Five layers, left to right, as the work itself runs: **why → law → Lean →
code → product**. A sixth, **method**, holds the sittings, the runs and the
files, for when a reader asks "how do we know".

| Layer | The thing on disk | Kind (grown kind under MIRA's) | Read from |
|---|---|---|---|
| why | an S or F statement he approved on 11 December | Claim · **Want** | `3-statements.md`, every entry |
| why | a lock, call, answer, Q, R; an answer or a line of the third sitting; an entry of 26 to 28 November; a dated ruling; the two lists; the stated lines; the final pass; D1 to D3 | Evidence · **Word** | the tables at the end of `LAWS.md`, `sitting-2-answers.md`, `sitting-3-answers.md`, `src-store/README.md`, `words.txt` |
| why | a question put to him (P1 to P18; the eleven of the third sitting) | Question · AskedQuestion | `PASS-3.md`; `START-sitting-3.md` with `sitting-3-answers.md` |
| why | a point not decided, or put off with a time it is due by (section L) | Question · OpenQuestion | `LAWS.md` section L |
| law | a law, 1 to 60 without 10 | Claim · **Law** | `LAWS.md` |
| law | the question a section answers | Question · SectionQuestion | heading from `LAWS.md`; the question's wording is mine |
| Lean | a `Prop` of `Machine/Laws/*.lean` | Claim · **Statement** | the Lean files and `LawsCheck.lean` |
| Lean | a statement proved false; a statement found weak; a fault of the core | Evidence · **Finding** | `ledger.md`, `check-neon-3.md` |
| Lean | a line of what the core still needs | Request · CoreRequest | `next-edition.md`; `sitting-3-answers.md`, "For the core's fourth edition" |
| Lean | the core, edition 3 | Entity · CoreEdition | `gate-2.md` |
| code | a build A to H | Entity · **Build** | `builds.txt`, pointing into the briefs and `NOW.md` |
| code | a sentence of the conformance harness | Evidence · Finding | `builds.txt`, pointing into `gate-2.md` and `V-report.md` |
| product | a thing someone can do | Claim · **Scenario** | `scenarios.txt` (mine), grounded in findings |
| product | a history X40 to X58; a trace; a ledger row; a red guard; a break found by the review of a build; the red team's list | Evidence · Finding | `histories.md`; `findings.txt` |
| method | a sitting, a run | Study | `studies.txt` |
| method | how a check is made | Protocol | `studies.txt` |
| method | a file evidence is read from | SourceDocument | made by the script |

### What I grew, and why each

**Kinds.** Each is a subkind: a node carries MIRA's kind first and the grown
one second (`["Claim", "Law"]`), so a reader that knows only MIRA still reads
the graph.

- **Law, Statement, Want, Scenario** under Claim. MIRA lacked a way to tell
  them apart, and the whole ask is about the differences between them.
- **Word, Finding** under Evidence. A Word is what Sid said at one sitting;
  its title is a session's wording of what he chose, and his own words sit
  beside it as a quote with its place. A Finding is what a run showed, with
  `on`: what it was shown on.
- **Build, CoreEdition, StoreAsBuilt** under Entity.
- SectionQuestion, AskedQuestion, OpenQuestion under Question, and
  CoreRequest under Request: only so a view can tell them apart.

**Relations: two.**

- **states** (Statement → Law, or → Want). MIRA lacked it. A statement that
  restates a law in Lean is the same claim in another language. If "proved"
  were written as "supports" and "proved false" as "opposes", a law would
  look refuted by a fault of the core, and `LawsCheck` says in so many words
  that a false statement does not say which of the law, the sentence and the
  core is wrong.
- **implements** (Build → Law). MIRA lacked any tie from an artifact to a
  claim. It is drawn where a build's brief names the law as its authority.

I did **not** grow a relation for tension between laws, for "leaves open", or
for "is checked on". Instead every tie carries two attributes:

- **sense**: what the relation means on this tie, in a few plain words. The
  table in section 4 lists the senses in use.
- **on**: for a tie from a finding, what the finding was shown on.

This is the one place I chose attributes over relations, on purpose: MIRA's
seven relations stay seven, a MIRA reader still sees supports and opposes,
and the finer reading is there for a view that wants it. The cost is that a
view which ignores `sense` will show "law 21 opposes law 18" with no more
said, and that reads harsher than the truth ("pulls against").

**Attributes** on nodes: `layer`, `groups`, `stated`, `at` on every node;
then per kind `backing`, `lean`, `code`, `check`, `breaker`, `wanted`,
`standing`, `rollup`, `his_words`, `status_line`, and (sixth pass) `no_law`
on a Want and `changed_in_the_last_pass` on a Law. The file's `grown` block
names each with its meaning.

**On every node and tie:** `at` (file, line, and for a judged pointer the
lines cut from the source) and `stated` (true: the source states it; false: I
drew it). Of 1,903 ties, 1,361 are stated by a source and 542 are drawn; 171
of the drawn are "this evidence comes from that sitting", drawn by kind.

## 4. Where each answer is in the graph

| The question | The path or attribute |
|---|---|
| Why do we want it: what does it answer | Law `addresses` → the section's Question; → an AskedQuestion (P2, P16) with its traces and options |
| Why: whose words | Word `supports` → Law, sense "stands behind". The Word holds `his_words` with their place. Want `supports` → Law where the tag names an S or F |
| How firm is that word | on the tie and on the law: `backing` (his decision; a statement he approved; his earlier ruling; stated to him on its own and let stand, in words; approved in a list; stated to him, not stopped; yes without reading; a session's). `forced` on a law marks a line a session wrote that is his to stop. The fourth class is new with the sixth pass: it is a line of the third sitting, put to him with no choice to make, to which he said a word of his own |
| What it holds up | Law `supports` → Law, senses "is needed by it", "forces it" |
| What it pulls against | Law `opposes` → Law, senses "pulls against it", "is an exception to it", "carves out of it", "bounds it". Law `opposes` → Want, senses "turns it", "retires it" |
| What it merely names | Law `textRefersToNode` → Law (read from the text) |
| Is it stated in Lean | Statement `states` → Law, sense "its comment opens with this law" or "also names" |
| Proved, false, stuck | Statement `check.status`, with LawsCheck's reason; rolled up on the law as `lean` |
| Which law a false statement is false on | Statement `check.false_on_laws`, from the lines of the next edition that name it; so `lean.level` tells "a statement of it is proved false" from "proved, under a wider statement that is false on another law's point" |
| Found weak | Statement `breaker.verdict`; a Finding (break n) `opposes` → Statement, sense "found it weak" |
| A fault of the core under it | Finding `opposes` → Law, sense "the frozen core does not hold it here", `on` core edition 3 |
| What the core still owes it | CoreRequest `request_target` → Law, with `reach`: does one person and her agents reach it |
| Is it built | Build `implements` → Law; `code` on the law; a harness sentence `observationBase` → Build |
| What it stops; what it makes possible | Law `opposes` → Scenario ("stops it"); Law `supports` → Scenario ("makes it possible") |
| Wanted or not, and who says | Scenario `wanted`, `wanted_by`; Want `opposes` → Scenario ("must not happen") or `supports` ("is wanted") |
| Does it still happen | Finding `supports` → Scenario, with `on`; rolled up as `standing.shown_on_the_store_as_built`, `shown_on_the_frozen_core` |
| What is open under it | Law `addresses` → OpenQuestion, sense "leaves it open", or "leaves it for later" where the third sitting put it off |
| Was the law changed after it was checked (sixth pass) | Law `changed_in_the_last_pass`; `lean.law_changed_after_its_statements` when the Lean statements were last changed before the page was. The level then speaks of the law as it stood before |
| Why does no law carry an approved statement (sixth pass) | Want `no_law`: one line that starts with its kind (outside waist 1; a gap; held by its three; struck; not settled) |
| How do we know | Study `grounds` → Evidence; Study `follows` → Protocol |

### One law, end to end: law 21, the silence timer

Everything below is in the graph; the lines are what a view would draw.

- **The law.** `proofs/LAWS.md:218-238`. Added in the first writing, touched
  in passes 2, 3 and 4. Its text names a default.
- **Why.** It answers section D's question (how owners decide together, and
  whether one can take a lane from the others), and three questions put to
  him: P3 ("I am here"), P4 (which acts answer a challenge), P16 (the timer
  and the door's two distances, taken up again at the second sitting).
  Behind it stand nine Words: lock 4 ("An opt-in silence timer, off by
  default"), call 3 (his words: "i do agree with 5 to 7"), answer 2 ("A yes
  yes"), Q4, Q16, the two lists, the stated lines, and the final pass (FP6,
  "yes to all", not looked over). `backing.strongest`: his decision.
- **Among the laws.** It needs law 19 (nothing can refuse an "I am here") and
  law 58 (a door's time is bounded, or one owner with stamped challenges
  removes the others at once). It is an exception to law 17 (a removal passes
  without the voices of those removed), and pulls against law 18 (none
  reaches T alone) and law 30 (ending a sign-in way ends no ownership by
  itself, yet with the timer on it does).
- **Lean, on core edition 3.** 15 statements open with it: 12 proved, 2 stuck
  (`aRemovalBySilenceIsTaken`, `anIAmHereIsTakenWhileSheOwns`: that a lawful
  removal, and an "I am here", is in fact *taken* is not proved), 1 proved
  false (`nonEscalation`, on the point of laws 53 and 54, the statement's to
  mend). Two were found weak in the breaker's last round
  (`aVoiceIsItsOwnersOwnAct`, `nonEscalation`). So its level is "stated, not
  all proved". Two faults of the core sit under it: K349 (a lent voice of
  her agent's stops her clock) and K319 (a challenge is held against a seat,
  not the person), and one line of the next edition.
- **Code.** Build C (`path2/voices`), on its branch, not merged; its sentence
  of the harness passes. No act is kept for good yet.
- **Product.** It makes possible "the owners who remain remove an owner who
  has gone silent" (wanted) and "ending a sign-in way removes the owners who
  signed in only through it" (not judged: section L lists it open). It stops
  "one owner, with challenges stamped behind and a removal stamped ahead,
  removes the others before they can answer" (only together with law 58,
  which is an assumption about a door that no gate checks) and "a lent voice
  keeps a gone owner" (which the frozen core still lets through: K349).

A reader who stops at "12 of 15 proved" would think the timer nearly done.
The graph shows what the three missing ones are: the two that say the timer
*works*, and the theorem that says nobody gets round it.

## 5. What a reader sees at the top, and how they go in

**At the top: thirteen cards and nothing else.** Ten sections of the laws (A
to J), each as its question, and the three theorems that cut across them (S,
who can block; T, non-escalation; U, non-interference). Each card shows its
`rollup`: how many laws, how its statements stand (proved, false, stuck), how
many unwanted things still happen on the store as built or on the frozen
core, how many points are open. Today that view says, without a click: D
(owners) is the heavy one (11 laws, 4 false and 5 stuck statements, 6
unwanted things that happen on `main`, 9 open points, and 4 laws that the
sixth pass changed after their statements were written), and T and U, the
two theorems that are the point of it all, are both proved false.

**One step in: a section.** Its laws in the middle, as cards with one line of
status. To the left what stands behind them, to the right the statements,
then the builds, then the scenarios. This is one group of the graph (`groups`
on every node). A group runs from 36 nodes (I) to about 210 (D), more than
the canvas shows at once, so inside a group a view should fold the Lean lane
and the why lane to counts until a law is picked.

**One more: a law.** The spotlight the canvas already has, with the lanes
kept: why on the left, Lean and code and product on the right, the other laws
it holds up or pulls against above and below. This is the worked example
above.

**Three lenses over the same graph**, each a filter on kinds:

- *Why*: Questions, Words, Wants, Laws. "Whose word is this, and how firm."
- *Proof*: Laws, Statements, Findings, CoreRequests. "What is not proved,
  and whose mend is it."
- *Product*: Laws, Scenarios, product Findings, Wants. "What can a person
  do, what can a bad actor do, and does it still happen."

## 6. What a view must show that kinds and ties alone do not

1. **Status, on the card.** `status_line` gives one line for a law, a
   statement, a scenario and a section. Behind it: `lean.level` (five steps,
   with `lean.rank` to sort or colour by), `code.level`, `backing.strongest`,
   `check.status`, `breaker.verdict`, `wanted` with `standing`.
2. **Which thing the status belongs to.** A law's card must not show a
   statement's "proved false" as the law's own. The law has a level; the
   statement has a status; the core has an edition; the build has a state.
3. **The sense of a tie.** The label on an edge is `sense`, not the bare
   relation. A tie with `stated: false` is drawn by a session and should
   look it (dashed, say).
4. **What a finding was shown on.** `on`, beside the finding and on its tie.
   A red guard is about edition 2 and is green now; an X history is about
   the store on `main`, which is what runs today.
5. **Layer and group.** `layer` gives the lane; `groups` gives the section.
   The canvas's own grouping by task must take `groups`.
6. **Standing is not a count.** The converter today works a claim's standing
   out by counting supports against opposes ("Contested (11+ / 2✕)"). On this
   graph that number is false: nine supports are nine Words and two opposes
   are two faults of the core. Standing is the attributes above.
7. **Whose wording.** `creator` is a session for every wording. Sid's words
   are only in `his_words` (and in `his_line` of a Want), each with its place.
8. **The date.** The graph is a snapshot of one commit (`made_from`). The
   statuses change daily, so a view should say the commit, and the pass the
   laws are at (`made_from.laws_pass`).
9. **What changed after it was checked (sixth pass).** A law with
   `lean.law_changed_after_its_statements` keeps its level, since nothing
   else is proved of it, but the card must say that the level is of the law
   before its last change. `status_line` says so.

### What part 2 has to change in the converter

`tools/mira-to-dg-jsonld.mjs` reads this file today without failing (653
nodes, 1,227 relations; run with `--out` to a scratch file, nothing in that
checkout changed). It does not yet read what is grown:

- It takes a node's first type only. The second type is the grown kind and
  needs its own schema, prefix and colour.
- It reads a `RelationInstance` as "opposes" or else "supports". The second
  type is the relation's name; `sense`, `on`, `stated`, `at` and `content`
  belong on the edge.
- It drops `states`, `implements`, `textRefersToNode` and `sourceDocument`.
- Its tasks are Experiment 1's six steps. Here a task is a value of `groups`.
- It computes standing by counting (point 6 above), and renames every node
  `exp1:CLM-20`. The ids here are already short and say what they are
  (`w1:law-21`, `w1:st-nonEscalation`, `w1:sc-…`).

## 7. What makes it again

`python3 -I make/build.py --repo <a clean checkout>`. Without `--repo` it
reads the tree it sits in, and says in `checks.txt` which sources differ from
the commit. It reads the mechanical parts from the sources
(the header of `build.py` lists each), reads the judgment from
`make/judgment/*.txt`, and writes `graph.mira.jsonld` and
`make/out/checks.txt`. A judgment line points into a source by file and
anchor words; the script finds the line and cuts the quote, and stops if an
anchor is gone. Two runs on the same sources give the same bytes (checked).

| File of judgment | What is in it | Lines |
|---|---|---|
| `scenarios.txt` | 67 product scenarios: who, wanted or not, which laws stop or allow each, which findings show it | mine |
| `ties.txt` | 26 pulls and 56 needs between laws; 43 ties from an approved statement to a law that serves it and 13 from a law that turns, retires, bounds or pulls against one; 6 approved statements that are one of another's three; 6 Lean statements that say an approved statement directly | mine |
| `wants.txt` | for 24 approved statements, why no law of Waist 1 carries them | mine |
| `findings.txt` | 33 findings a scenario stands on that no table gives | titles mine, text cut |
| `builds.txt` | which laws each brief names; each build's state; eight sentences of the harness | pointers |
| `studies.txt` | 17 sittings and runs, 7 methods, 2 things findings were shown on | pointers |
| `sections.txt`, `law-names.txt`, `statement-titles.txt` | the 13 questions; a short name for each law; 17 titles that a Lean name cannot carry | mine |
| `words.txt`, `open.txt` | the four tags that name no table row; which laws an open or later point, a question of the third sitting or a line for the next edition is a point of | pointers; mine |

## 8. Which of this is my choice, and can be turned

- **The law is the unit, and sections are the groups.** Another cut: by the
  act a person does (make a lane, give, close), across sections.
- **A Want is a Claim and a Word is Evidence.** The S and F statements could
  have been Words too. I made them Claims because a history is "against" them
  in the source's own heading and a Lean theorem can state one directly (S34,
  the proof he asked for by name, is what `nonInterference` states).
- **`sense` and `on` as attributes, not new relations** (section 3).
- **Two relations grown, not more.**
- **A proof is an attribute of the statement, not a node.** Only what is not
  a plain "proved" has a node: a false row, a break, a fault.
- **Run 3's 24 causes and the 46 red guards are attributes** (`run3` on a
  statement, `lean.guards` on a law), not nodes: they are about edition 2.
- **The five steps of `lean.level`**, and that a law takes "proved false"
  only from a statement the next edition's list says is false on that law.
- **Every scenario**: its wording, who does it, and its ties to laws. Where
  Sid's word says wanted or not, the pointer is to his word; elsewhere
  `wanted_by` names a session. 21 of 67 have no finding and are marked
  `proposed`.
- **(Sixth pass) A line of the third sitting has a class of backing of its
  own**, between his earlier ruling and a list approved whole: it was put
  to him on its own with no choice to make, and he answered it in words.
- **(Sixth pass) An approved statement can be tied to another** ("is one of
  its three"), where its own entry says it is three others and nothing more.
- **(Sixth pass) `no_law` and its five kinds**, and every reason in it.
- **Every "pulls against" and "is needed by" between laws.** Each rests on a
  line of the page that I point to, but the reading is mine.
- **The thirteen questions and the 59 short names.**
- **The open points are Questions that a law `addresses` with the sense
  "leaves it open"**, not a relation of their own.

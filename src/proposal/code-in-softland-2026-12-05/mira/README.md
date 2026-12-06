# The experiment, as MIRA records

Sid asked on 6 December 2026: "ok can you describe the research using
https://mira.science/ framework or schema?" This folder is that description.
It adds no finding. It puts the night of Experiment Sheet 1 into MIRA's form,
so that the form can be judged beside the account (`../REPORT.md`, `../page/`).

MIRA (Modular Interoperable Research Attribution) is a draft schema for
research records: Question, Claim, Evidence, Study, Protocol, Request and
SourceDocument, joined by named relations. Its own README calls it "a DRAFT
version of the preliminary schema", and its header says version
"0.1 (tentative)".

## What is here

| file | what it is |
|---|---|
| `graph.mira.jsonld` | the records, in MIRA's JSON-LD: 259 of them |
| `index.html` | the picture: each record is one mark, sorted under the six lines of the sheet or pulled by its relations, with text only for the mark that is picked |
| `ledger.html` | the same records as one page of text, which also says where MIRA fits this experiment and where it does not. It was the page until Sid found it unreadable |
| `source.py` | what a session wrote for this form: the studies, the protocols, one observation for each Evidence record with the file it rests on, the open questions, the requests |
| `build.py` | builds the records from `../page/data.json` and `source.py`, checks them, and writes the three files above |
| `map.html` | the picture's look and its script; the build puts the records into it |
| `check.js` | does in a headless browser what a reader would do with the picture, and says what held |
| `render.py`, `template.html` | the text page: the records rendered, and its own sentences |

Made again with, from the experiment's folder:

    python3 -I mira/build.py
    python3 -I mira/build.py --lines     # each observation beside the lines of its file
    node mira/check.js                   # the picture's behaviour, after a build

## How the night maps onto MIRA

| MIRA's record | here | records |
|---|---|---:|
| Question | the six lines of Sid's sheet, word for word (container `#sheet-1`), and seven questions that the night left open (`#open`) | 13 |
| Claim | four groups, kept apart by container: what the account takes from the runs (`#account`, 24), the guesses written before the runs (`#guesses`, 29), sentences drafted for a next sheet (`#drafted`, 3), the session's proposals (`#proposals`, 4) | 60 |
| Evidence | one observation each, in the past tense | 120 |
| Study | a run, a count or a reader's check: 27 that ran, and 2 that a request asks for (`#planned`) | 29 |
| Protocol | what was written before a run: the procedure, each brief, the trial's tasks. The record's id is the file's address | 19 |
| Request | what comes next, each with the claim that it would test | 7 |
| SourceDocument | the report and the notebook | 2 |

Each Evidence record has one `observationStatement` (the claim it speaks to),
one `observationBase` (a result file at commit `dd99dce`), `is_grounded_in`
(its study), `sourceDocument` (the report, or the notebook where a number is
only there), and `supports` or `opposes` where it does either. Its `content`
names the lines of the file.

## The picture

Sid, on the text page, 6 December 2026: "there is all this wiring but no
idea of the cohesiveness or how to understand this", and "the goal is for
me to be able to understand this on the get go". That page had to be read
whole before any of it meant something. `index.html` is now a picture, and
the text page is kept as `ledger.html`.

**Sorted by the six lines** is what opens. The six lines of the sheet are
six columns. A row is one claim, with one mark for each observation that
bears on it: a circle that supports, a triangle that opposes, a ring that
speaks to it and settles nothing. The rows stand in four bands, the same
across the columns: taken from the runs, guessed before the runs, drafted
for a next sheet, proposed by the session. Under the columns stand the
studies, each placed at the mean of the columns that its observations bear
on, with a line to each of them; then the protocols; then what is left
open. A mark that is picked shows its relations as lines and its text in a
card, with a link to the lines of its file.

**Pulled by relations** is the same marks in a force layout: each is pulled
toward what it is related to, and the six lines are held in place. Its
script is in the page, about sixty lines, with no library. An observation
keeps the shape and colour of what it says of its own claim; its other
relations are lines.

Choices a session took here, each Sid's to turn:

- **The sorted view is the one that opens.** MIRA's relations have a
  direction, and a layout by layers gives that direction a place: a
  question above its claims, a study below them. In a force layout a place
  means nothing by itself, and at 229 marks and 367 lines it shows that
  the records hang together and little else. It does most with one line of
  the sheet picked, where it draws that line's part alone. Sid's own
  thought was that it might serve "on sub groups".
- **No third dimension.** Nothing in the records has a third axis, and
  depth hides marks behind marks.
- **An observation is drawn under each claim that it bears on**: 154 marks
  for 120 observations. Picking one lights all of its marks.
- **Guesses are ordered by their marks**: only supporting ones first, then
  some of each, then only opposing ones. The order is the page's. The
  records hold no verdict.
- **Supports is a blue-green and opposes an orange-red**, and the shapes
  differ too. Plain red and green fail readers who do not tell them apart;
  this pair passed the charting skill's check for that, in light and dark.
- **On a phone a tap inside a row picks the row's claim**, and its card
  lists the observations: one mark is too small for a finger.
- **Not drawn as marks**: the two documents and the one maker of every
  record. The seven containers are the groups in the picture.

Checked: `check.js` passed its 25 lines (hover, click, keyboard, drag, tap,
a change of width) in headless Chromium at 1280 and 390 pixels, and a
session looked at the picture at 390, 1000, 1280 and 1600 pixels, light and
dark. Not checked: Safari, Firefox, a real phone, a screen reader, and the
page's fonts, which this container cannot fetch.

## Choices a session took, each Sid's to turn

- **Every record names the session as its maker.** A record is made by
  whoever writes it. Sid's six lines are quoted word for word in six
  Question records, and his authorship is a sentence in each. Nothing is
  signed as his.
- **`created` is the day the record was made**, the same for all. When a
  guess was written is in the notebook, and in a sentence of the claim.
- **No verdict is computed.** A guess that held in part is a claim with
  supporting and opposing observations. MIRA: "Nothing in the schema
  computes a value."
- **How firm a claim is** is a sentence in the claim's `content`. MIRA has
  no slot for it yet.
- **A proposal is a Claim**, not a Request: MIRA's Request asks for a study,
  and the proposals are things to do. The schema's own file leaves this
  open: "We may want to say that engineering goals are a variant of
  scientific questions, and engineering proposals are a variant of claims."
- **The comparison that costs money is not a Request.** An outside reader
  proposed it; spending is Sid's, and the session does not ask for it.
- **Ids are relative** (`#q1`, `#e-share`): they stand for this file. A
  protocol's and a document's id is the file's address at the commit.

## What the build checks

It writes nothing when one of these fails.

- Each relation's domain, range and count, from a table that a session took
  from `mira.yaml`, `mira.ttl` and `sioc.yaml` by hand.
- Each observation's file is in the repository at commit `dd99dce`, and is
  one of its study's result files.
- Each number in an observation is on the account's page, which was audited
  twice, and stands in the observation's file as a number of its own. Of the
  120 observations: 72 have every number as the file writes it; 15 have it
  rounded from the file's (2.2 from 2.21); 16 have it worked out from the
  file's numbers (a sum, a ratio, a difference), and the build works it out
  again; 17 carry no number.
- The numbers of an observation stand within thirty lines of each other in
  the file, or on lines that `source.py` names. The lines go into the record.
- Each guess's observations fit what the account's page says of it: only
  supporting ones for a guess that held, no supporting one for a guess that
  did not, and an opposing one, or one that settles nothing, for a guess
  that held in part. As built: 6 guesses with only supporting observations,
  4 with only opposing ones, 16 mixed, and 3 that could not have failed.

A session then read every observation once beside its lines
(`--lines`). The first run of the check refused 43 numbers, and the reading
found 16 more observations whose number stood in the file somewhere other
than where the sentence meant: a count inside a commit's hash, a rate in
another table. All are mended.

## What was not checked

- MIRA's own validator (its SHACL shapes) was not run: the container has no
  RDF library.
- Nobody but the session has read these records. By MIRA's ladder (an AI's
  first draft, in expert review, expert-verified) they are all at the first
  step.
- The check finds a number in the lines of a file. It cannot tell that the
  sentence around the number says what the file says. The reading was for
  that: one reader, once.
- Three claims of the account have no observation (`#t1.2`, `#t2.2`,
  `#t6.1`). They are views of the session, and the records show that.

## What was read, and what could not be

Read on 6 December 2026, from hosts that Sid allowed for this task
(`mira-science.github.io`, `stencila.io`, `mira.science`, `www.mira.science`):

- the schema's published files at `mira-science.github.io/schema/`:
  `mira.yaml`, `mira.ttl`, `mira.jsonld`, `mira.shacl`, its imports, and its
  README;
- MIRA's pages at `mira-science.github.io/epistack-competition/` (grammar,
  walkthrough, cases, the protocol's questions and answers, the prototypes,
  how it was made) and `llms.txt` there;
- Stencila's pages on its MIRA format at `stencila.io/docs/formats/mira/`.

Not read:

- **The schema's repository** (`github.com/MIRA-science/schema`): attaching
  it to the session was refused. Its published copy was read instead. The
  repository would add its issues and its history, and the newest files if
  the published copy is behind.
- **`mira.science` itself**: it answers a script with a check for people,
  which was left alone. So the workshop's own account of what was built was
  not read.

## Found in MIRA's published files

- The JSON-LD context gives the word `Study` the meaning `mira:Protocol`.
  A study is written here as `mira:Study`, which the same context reads
  rightly.
- In `mira.ttl` the class `mira:Protocol` carries the label "Request".
- `observationStatement` has no description in the schema. These records
  follow MIRA's published example, where it names the claim that an
  observation speaks to.

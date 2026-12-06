# Softland code in Softland: what the night found

Experiment Sheet 1, run 5 to 6 December 2026 in one cloud container. The
subject is the repository at commit `26937a0e`. Every act of the night went
into a store that ended with the container, which you allowed for tonight
because the container cannot reach your depot; the acts are kept as files
under [runs/log/](runs/log/) (whole where a run changed code, one line for
each act where a lane holds a bulk import; the three replays' whole acts,
25 MB, went to you as an archive and have an index there). The branch
`claude/lucid-brahmagupta-kw7ryp` was pushed during the night, on your
word; nothing was merged and no pull request was made. The notebook, in
the order things happened, is [LOG.md](LOG.md); the procedure fixed
before the first act is [PROTOCOL.md](PROTOCOL.md); the page that shows
one file as it sits in the store is [page/index.html](page/index.html).
On 6 December the page was arranged again as an experiment's account,
a question for each line of your sheet, after you read it (the
notebook's last entry). This report is as it was.

This is the report's third form. An examiner was set on the first, to
break it, and found sixteen things
([runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md)). It read the
second as it stood at 22:00 and found thirteen more
([runs/examiner/FINDINGS-2.md](runs/examiner/FINDINGS-2.md)), three of
them in what the session had taken over from its first read without
checking. "The first draft" and "the second draft" in this text mean what
the examiner read each time. Nobody has tried to break this third form.
Five things in it the examiner never saw: the turn's times on a quiet
machine, the slow proof timed test by test, which commits can reach that
proof, the change count held against age, and the count against
functions of the same size, which was made because of its second read.
After 22:40 five more things went in, and nobody but the session has
seen those either: a builder's check of the numbers against the kept
outputs (seven changed), runs of the proofs that the trial's check
leaves out, the judge's own run, the slow proof run as it stood at ten
earlier commits, and a sampler's count of where that proof's time goes.
A second builder then held the numbers of these five against their
files and found six things, all small and all changed
([its reply](runs/audit-2/REPLY.md)). It checks numbers and not what a
sentence makes of them.
The judge's run and the history were made because the session read a
file of the repository late, and each changed what this report says.

Three words are used in one way throughout. **Ran** means a program printed
it tonight. **Read** means it stands in the repository's source or docs.
**Judged** means it is a view of the session, or of a builder where named.

## The answer, short

**1. Softland's code can sit in Softland's store today, as text, and come
back with the same bytes. That was nearly certain before the first run.**
Ran: every text file of the repository (3,551) went in cut into parts
(59,752 parts, 315,118 facts, 1,239 acts, none refused) and came back with
git's own id for each file's content. The store's own source and proofs
(135 files), brought out of the store as a tree, passed five of the
store's proofs with the same counts as a clean checkout. Judged: a cut
that tiles a text gives the text back if the store returns each value as it
was given, so the run could hardly have failed. It is a check that the
store and the wire lose nothing over 116 MB of text. It is not a finding.
What did not come back is what was never written: a file's mode. Git's 13
symbolic links come out as plain files that hold the link's path.

**2. What the runs showed that was not known beforehand** (each is one
repository, one run, and says so where it stands below):

- Over the 96 commits that change the kept source, **57% of the changed
  parts were changed in their prose alone** (the docstring), and docstrings
  are 35% of the source's bytes. One merge carries more than half of those
  changes; without the three largest commits it is still 38 to 40%. **This
  is Softland's own way of writing:** in six other Clojure repositories the
  same count gives under 3% in four, 13.6% in one, and 14.7% in one where
  it is the version text of the project files (2.9% without those).
- The **tables that hold code** (14 of 1,160 definitions, among them the
  act's shapes, the rule checks and the commands) **are changed three
  times as often as computation, part for part, and mostly as code.** A
  table is larger than a function and older, and larger and older parts
  are changed more. Held against functions of its own size, for the time
  that each part was alive, a table is changed 1.5 times as often, and 2
  times for changes of code. The second draft divided by bytes, got 1.2,
  and called that "size taken out"; the examiner's second read showed
  that a division by bytes takes nothing out. Two of the fourteen carry
  36 of the 85 changes. In the four other repositories with ten tables or
  more, counted on the parts at their heads against functions of the
  tables' size: 1.4 in one and 1.7 to 1.8 in another (Softland that way:
  1.8), 0.6 in one where six very large tables take 24 of the 27 changes,
  and in one no table changed.
- **In the tables, what changes in a row is code.** Of the 64 changes of
  code to the tables, 54 changed rows that hold code or name a function,
  and 8 changed rows of plain data. That was open. Two other numbers of
  the same count were not, as the examiner showed. That 129 of the 140
  changes to declared data "changed rows" follows from the rule: a row
  is a top-level entry, and whatever changes inside one makes it a
  changed row. And that the plain values' changed rows are plain follows
  from what a plain value is.
- **A part is finer than a file and coarser than git's lines.** In the one
  real merge of this repository where both sides changed the same Clojure
  files (9 files), both changed the same part in 7; git stopped in 2 and
  merged 5 with no word.
- **In a lane that two writers share and that already holds the place,
  the careless writer wins in both orders of sending.** Sent last, it
  covers the careful writer's text. Sent first, it makes the careful
  writer, who named the fact that it read, the one refused. Where the lane
  does not hold the place yet, whoever is sent last is read and the other
  is lost with no word.
- **An agent that had the store alone, and no file, made the same three
  small changes as an agent with files, and all six passed the trial's
  check.** The check is the session's: a check for the task and the
  store's four pure proofs. Three more of the store's proofs, which both
  agents changed and the check does not run, were run afterwards on
  their trees, two of them on Rama's in-process cluster: all pass. That
  still does not show that nothing else is wrong, and in the third task
  something is. The store's agent also renamed a keyword whose reader
  lies outside the trees that were in the store; its search of the store
  found no reader, and it took that for none. No run shows the fault:
  the reader is a judge whose own run fails before any change, by the
  repository's own word. On time the run says nothing: the conditions
  were not equal, by the session's own faults, and the two clocks do not
  end at the same thing. What both waited on was the whole check, and
  nearly all of that is one proof (the next point), which in two of the
  three tasks does not load the files that were changed.
- **The store's slowest check took nine seconds on 12 October, and its page
  still says "a few seconds".** The read path's pure proof is nearly all of
  the whole check: four and a half minutes at the subject in this container,
  where the store's other three pure proofs take ten seconds together. Run as
  it stood at ten earlier commits, on the same machine: 9 s on 12 October, 87
  s on the evening of 27 November, and 317 s at a commit of the night that
  followed, the one that changed the proof (at the commits between, it does
  not load). In that step the worlds that it walks multiplied five to thirteen
  times, by its own count, with the same number of checks: a read's rights had
  become a query of their own, and the proof plays every order of that too.
  Nothing reported it, since no check holds a time or a count of worlds. A
  sampler puts two fifths of the proof's time in one function of the store,
  which works out what a read wants from nothing in each step, and a fifth in
  the proof's own set of worlds seen. And half of the 96 commits change no
  code in a file that this proof loads. The session had its own four and a
  half minutes for most of an hour before it read the page's sentence.

**3. The most useful thing the night leaves is a list of fifteen things
that the store does not yet have for this use,** each met in a run and
given below with the store's own word or the line of source. Ten of them:
a write that holds only if the place is still empty; a read as of a stamp;
a way to take a covering fact away again; any check of what an act says it
was based on; a read of "the places that two lanes both hold"; a read of
"what nothing points at"; a find by text or by the start of a path; a way
to find a lane again whose id was not written down; a change of more than
256 facts taken whole; and a rule for two parts with one order number. The
fifteen are not all yours: five are rules of a gate, two are kinds of
value, six are reads that a session may build, and two belong to the tool
that writes code in. The section sorts them.

**4. On "CRUD against pure code in data":** this is the line of your sheet
that the night answered least, and the examiner said so. The session read
your two words its own way (under "CRUD" the store holds the fact and code
is made from it; under "pure code in data" the store holds the text) and
sorted the code by a rule of form. By that rule a tenth of the definitions
in the trees that were looked at are data, and nine tenths are
computation, which stays text. That tenth takes a tenth of the changes:
the first draft's "it is where the change is" was false. By their names,
70 of its 119 are the store's description of itself (rules, shapes, keys,
words, limits). In the tables, what stands in a changed row is code, so a
table is not CRUD as it stands; the plain values are plain by what they
are, and the count cannot see a change in the form of their fields. The
code already keeps a number in one of three places by who may change it:
a limit of the floor is a `def`; a number "with its default" can be given
by whoever opens the store; a lane's settings and every permission are
facts. So what those who use Softland may choose about the store itself
is CRUD already. What they may want to choose in the tools around it was
not looked at, and the one case of yours that this report quotes is such
a choice that sits in code. Ran, three cases made from facts: the six
limits and the store's keys came back byte for byte; the command line's
table came back as the same forms and not the same bytes, since a line
break is no fact; and a new command was 7 facts and one run of the maker,
and then ran from the tree out of the store. Your line begins "smth I
understand". The nearest the night comes to it is a warning: plain rows
are not enough. In the second case one plain fact of the store's keys
decided who may write a setting. Whether a thing can be CRUD for you
turns on whether you can foresee what a change of one row does, and no
count of forms shows that. Which things those are for you, nobody asked;
it is the first question of the next sheet.

**5. On research: from tonight's runs as they are, none.** The claims that
held could not have failed. The numbers that could have are from one
repository, or from a first count over six others in which no row was
checked by hand. And nobody read a paper in full. The examiner, asked to
break this judgment too, found it right, "and not too modest", and found
two places in the first draft that were still too proud; both are
changed. What the night is good for is named in "What research could come
of it".

**6. What is yours to decide** is collected at the end, sorted by whose
each thing is. Two things that the night ran into you have decided: an
experiment's log is kept for good (2 December), and time travel comes
later (14 October). A third you have given a direction for, and nobody
has designed it: of two writers of one thing you said on 27 November that
such cases "should be raiesed and decisions lay on that group or lane";
how both are kept is an open entry of the open page (C3), and the store's
model page has it under "Not decided, and not built". One thing the first
draft missed comes first now. By a pick that a session made on 2 December,
and that is yours to turn, no rule of a gate changes after the first kept
act until the rules' edition can be marked. So a kept run of this study
and the gate rules that this study asks for stand in an order, and the
order is yours. Several other things are not rules of the store at all
and belong to whoever writes code into a lane: what makes a piece of code
the same thing tomorrow, whether a gap is a thing, whether the docstring
has a place of its own. The names of their keys are theirs too: by your
decision of 28 November a fact's key is an id, and a lane may make a key
a thing of its own. The second draft called those names yours once a log
is kept; the examiner's second read found that this goes against that
decision.

## How the sheet became runs, and where the session was wrong

Your sheet names a task and six lines under "why". The session read three
different things under the task, and kept them apart all night:

1. the code is **stored** in Softland (the store holds the text, and files
   are made from it);
2. the code is **understood** by Softland (one can ask who uses a thing,
   what changed, on what grounds);
3. Softland is **built from** inside Softland (a change in the medium
   becomes a change in the running system).

How much the medium knows about code is a scale: bytes, text, named parts,
relations, a declared model with code made from it, code that the medium
itself runs. Each step up needs something that knows the language. Tonight
went up to the fifth step for three chosen cases, with two outside tools
doing the knowing (a parser's cut, clj-kondo's uses).

A second frame is yours, from June: "we can play around with the idea of
situating and grouping functions in different ways and preserving their
edit, semantic, relational and ofcourse buildable as a cog in wheel
property as well." Four properties, and a run for each: **edit** (the
loop's changes, two writers, the trial), **semantic** (the cut's kinds and
names, the sort), **relational** (the uses as facts), **buildable** (the
tree out with git's ids, the proofs run in it, the second turn).

The first procedure had seven passes and seven guesses. At 19:50, with the
first results in, the session saw that its headline ("comes back byte for
byte") was true by construction, and added runs whose results it did not
know: the id as content, two writers on one file, the second turn, a count
of where changes go, and a trial of an agent that builds with the store
alone. An outside view, asked for with no sight of the session's own (its
page is [runs/related-work/VIEW.md](runs/related-work/VIEW.md)), then
showed that the two-writer run also follows from the store's model page: it
checks that the store does what its page says. Its eleven weak points led to
five more runs (git with a file for each part, the repository's own merges,
a second rater, other repositories, a check of the matcher).

Where the session's view was wrong or changed, in the order it happened:

- **"Byte for byte" is not a result.** See above.
- **A commit's changed parts are not a small share of its files.** Guessed
  under 15% of the changed files' bytes; ran 37.5%. Changes land in large
  parts: namespace docstrings, and functions such as the runtime checks'
  `run!` of 64,053 bytes.
- **Keeping the docstring apart saves few bytes.** Guessed that it would
  cut what parts write to 55 to 75%; ran 86%. Its worth, if any, is in
  telling a change of meaning from a change of words, not in bytes.
- **Plain values do not change less often than computation.** Guessed
  less; ran equal (203 against 200 changes per 100 parts).
- **"A finer grain means fewer conflicts" is wrong as the session would
  have written it.** A part is coarser than a line. A store that holds one
  fact for a function sees two writers at one place where git, merging by
  lines, sees none.
- **"The store lets both writers through" is not a good by itself.** Nothing
  stops, and nothing is destroyed (the log keeps both texts). What is lost
  is the knowledge that two writers disagreed, unless a read gives it.
- **Facts that a client writes and that could be computed are caches.** The
  uses, the code made from model facts and a proof's result are each true of
  one moment. The root page's stop on caching applies; the stack's own
  answer is state that a topology makes from the log.

Where the examiner then found the first draft wrong, after the session's
own review had passed it. The heaviest of sixteen:

- **A kept run was offered with no word on what it freezes.** By a pick of
  2 December no rule of a gate changes after the first kept act until the
  rules' edition can be marked. A kept run of this study would freeze the
  gate rules that this study asks for.
- **Two writers was written as decided in one place and as not decided in
  another.** Your words give a direction; "the store takes both" is a
  session's reading of them; the design is an open entry of the open
  page, which the first draft cited nowhere.
- **"Tables are changed three times as often" left size out.** A table
  is two and a half times as large as a function. The examiner divided by
  bytes and wrote "mostly size", and the session took that over; the
  second read took it back (below).
- **"It is where the change is" was false.** The tenth of the code that is
  data by its form takes a tenth of the changes.
- **"At run the floor cannot be facts" was too wide,** and against your
  decision of 7 October that a gate reads each key's grammar from its own
  lane.
- **"Three identities came out, as you said in June" put the session's
  three on your line.** Your line answered a page that named three others.
- **"A lane as the unit of permission"** brought back what you cut from
  the lane's sentence on 27 November.
- **The research passage called a comparison "the one with a real claim"**
  and left out that the study "does not need this store", and what it
  would cost.
- **The sheet's line on CRUD was answered least.** One count was added for
  it after the examiner, with a guess before it.
- Eight small numbers were wrong or said more than their run, and several
  results stood on files that lay only in scratch.

Where the examiner's second read found the second draft wrong. It read
the report as it stood at 22:00, and its thirteen findings are
[runs/examiner/FINDINGS-2.md](runs/examiner/FINDINGS-2.md). Three began in
its own first findings, which the session had taken over without checking
them; it says so at each. The heaviest:

- **Dividing by bytes does not take size out.** It would only if changes
  rose in step with bytes, and they do not: a function over 4,000 bytes is
  changed eight times as often as one under 200, and is over twenty times
  as large. So "mostly size" and "with size taken out, no direction is
  shared" did not follow. Held against functions of its own size a table
  is changed 1.5 to 1.8 times as often, and the count is in this report
  now in place of the division.
- **The trial's "finished", "in the same time" and "not twice as slow" said
  more than its check and its clocks show.** All six passed the trial's
  check. That check cannot see what lies outside the kept trees, and the
  store's agent renamed a keyword that is read there. The two totals of
  33 minutes end at different things. And a run that shows nothing about
  speed cannot judge a guess about speed.
- **The names of keys were put under "yours".** By your decision of 28
  November a fact's key is an id and a lane may make its own. They are
  theirs.
- **Two of the three headline numbers of the count of rows could not have
  come out otherwise,** by the count's own rule and by the sort's.
- **"It predicts no direction and no size" was wrong** of the outside
  view's comparison: it predicts a direction. That was the examiner's
  error first and the session's second.
- **One of the four drafted sentences was no candidate:** its drafter
  held it false, and its second half was already false by the night's own
  two-writer run.
- **"Your layer" was put on a third job** (several acts taken whole), and
  "a setting of the lane" on a thing that is not one of the lane's three
  settings.

## What was found, by the lines of your sheet

### "Curious what it would look like"

The page shows `src-store/softland/store/gate/stamp.clj` three ways: as git
holds it (1,511 bytes), as one value (a thing for the file with its path and
its text), and as parts (a thing for the file; four things for its parts: the
`ns` form, a gap, the `defn` of `next-stamp`, a gap; each with its kind, its
name, its order number, its text and a fact that points at the file).

Ran, in numbers. "Kept" is the store, the wire, the command line, the
runtime, Auth, their proofs and `deps.edn`: 135 files.

| what went in | files | parts | facts | acts | came back with git's id |
|---|---:|---:|---:|---:|---:|
| every file, each as one value | 3,868 | | 14,937 sent | 96 | 3,296 files, 17.9% of the bytes |
| every text file, as parts | 3,551 | 59,752 | 315,118 | 1,239 | 3,551 of 3,551 |
| "kept", as parts | 135 | 6,097 | 28,239 | 112 | 135 of 135 |
| the uses inside "kept", as things | | 30,653 things | 91,959 | 361 | (not files) |

([runs/pass-a/RESULT.md](runs/pass-a/RESULT.md),
[runs/pass-b/RESULT.md](runs/pass-b/RESULT.md),
[runs/cut-c/RESULT.md](runs/cut-c/RESULT.md).)

### "how storing in different way than files can work out"

Judged: a file does seven jobs at once. It is a name (the path), an order
(forms in sequence, and in Clojure the order has meaning), a unit of
loading (a namespace), a unit of saving and of conflict (git merges by
lines within a file), a unit of permission, a unit of reading (what one
opens) and a unit of history. In the store they come apart: an id, a fact
for the name, a fact for the order, a fact that points at the file, a place
as the unit of conflict, permissions as facts of their own (today a
permission's default group is a lane), acts as history, a query as the
unit of reading. Which of them must stay together is the language's to
say: in Clojure the namespace stays a real thing.

Ran, what came apart well:

- Every text file comes back from parts. A reader that is given only a
  lane's id finds every file by range reads.
- A change is one fact: `max-facts` from 256 to 300 was one act, answered
  in 282 ms; the tree out then differed from git in that one file, and the
  proof that checks the limits failed in 6 of its 754 checks, as it should.
- Who uses a thing is a read: the four users of `next-stamp` in 16 reads
  and 0.31 s.
- Two lanes over one base give two versions of the code at once, with no
  copy of what they share. For this one case that did what your June line
  describes: "the last commit is its base layer whatever i build on top is
  in the active layer". The two are not one thing. A lane is the store's
  unit of order ("What one gate puts in order is a lane", in the sentence
  you approved); your layer is a group of acts of any size. They matched
  tonight because the program put each group in a lane of its own.

Ran, what did not come over, or only with a cost:

- **Bytes.** 317 files are not text, and the store has no value for bytes.
  They are half of the repository's bytes.
- **Large values.** A value holds at most 65,536 bytes. As whole files, 255
  text files are over it. As parts, two parts of "kept" are over it, both
  data files of one form each (125,682 and 379,123 bytes), cut further
  into chunks.
- **The largest function** of the kept trees is 1,483 bytes under the limit
  (`run!` in `test-runtime/softland/runtime/checks.clj`, 64,053 bytes).
- **Five of 814 Clojure and EDN files** could not be cut by the parser (four
  hold `byte/1`-like tokens of the rig, one an invalid keyword); they fell
  back to lines.
- **Order.** Two parts added at the end of one file by two writers got one
  order number. Which came first in the file was decided by the hash of two
  random ids, and the program's two readers disagreed.
- **A change larger than one act.** An act holds at most 256 facts and is
  the unit that is taken whole. Replayed as acts, 40 of the history's 97
  commits needed more than one act, so a reader between two of them sees
  half a commit.
- **The past.** A table holds the current fact at each place. To make the
  tree as it was at an early commit, the program read every act of the
  lane and applied the accepted ones in the order of their stamps.
- **A file's mode.** The program wrote no fact for it, and the compare held
  content ids only. Git's 13 symbolic links come out as plain files that
  hold the link's path (one is in the kept trees, `src-store/AGENTS.md`,
  and the trial's trees show it), and 22 files would lose their executable
  bit.

Not tried, and the examiner is right to say so: every shape that was
stored tonight is a file in pieces. Each part hangs on its file, the
file's order is the only order, and every read made files again. Your
June line asks for more than that: "situating and grouping functions in
different ways". No run kept a grouping other than the file as a stored
thing. The nearest was the trial: its agent never saw a file. It read and
changed parts that a search or a name had found, across files, and files
were made only for the build.

### "How much can file → DB extraction can work?"

By the steps of the scale, each with what ran:

| step | what does the knowing | how far it went |
|---|---|---|
| bytes | nothing | not at all: no value for bytes |
| text | nothing | every text file under 65,536 bytes as one value; every text file as parts |
| named parts | a parser (rewrite-clj) | 809 of 814 Clojure and EDN files; 1,226 forms in kept source, each with a kind and a name |
| relations | clj-kondo | 70,109 uses on 30,133 distinct edges, and 567 requires. From the kept source alone, 79.2% of 16,056 uses point outside it (`clojure.core` 66.3%, Rama 12.1%); from all of "kept", proofs included, 59.0% |
| a declared model | a maker written for each case | three cases (below) |
| code the medium runs | | not tried |

Judged: extraction is complete where it asks nothing about meaning (text,
parts), as good as the tool where a tool exists that knows the language
(names, uses), and is design work, case by case, where the meaning is the
point (a declared model). "As good as the tool" has a hole that ran: for 7
functions written with a `declare` before them, the uses joined the
`declare` and not the function, so the store's answer to "which
definitions of `src-store` does nothing use" was 20 where the tool's own
file says 13. The step from text to parts is free for a language whose
forms a parser can cut; markdown was cut by sections and other text by
runs of lines, which are parts with no meaning.

Your June line on code says: "it does come out with 3 identies .... what
is the native one and what is derived". It answers a page that named three
structures which code arrives with: git, names, and the reference graph.
The session ran three rules of its own for what makes a thing the same
thing, and they are not those three: an id made from the name, an id of
its own, and the content as the id. An id of its own is not among yours,
and the reference graph is not among the session's. What the runs were
held against is your question: which is native, and which derived. Ran:
the 97 commits that touch the store and its proofs, replayed as acts
three times, each time with another rule
([runs/pass-c/RESULT.md](runs/pass-c/RESULT.md)). In each the tree at four
commits equals git's.

| | the id is made from the name | an id of its own, kept by a matcher | the id is the content |
|---|---:|---:|---:|
| facts for 97 commits | 47,748 | 67,835 | 25,386 |
| facts for the median commit | 99 | 148 | 72 |
| acts | 256 | 331 | 179 |
| a commit that moves 13 files | 3,689 facts, 15 acts | 199 facts, 1 act | 173 facts, 1 act |
| a word renamed through the tree | 371 facts | 780 facts | 502 facts |
| a past tree | by reading every act of the lane | (the same) | by reads alone |

The session guessed a median of 30 facts or fewer, and that the id of its
own would be the cheapest. Both wrong. The id of its own wrote the most.
The session's reading of why is a fault in its own matcher: it matched
gaps (blank lines between forms) by equal text, 29,816 times, and a gap of
two newlines is the same text as a hundred others, so parts were numbered
again all around them (25,930 of its 36,452 replacing facts are order
numbers). That is a count. The matcher was not mended and run again, so
no run shows this rule cheap. Text that has no identity of its own must
not be matched by its content. A reader that saw 200 of the matcher's rows
and not its reasons agreed with every match by kind and name (50 of 50)
and with 46 of 50 by near-equal text; of the 50 matches by equal text, 42
were gaps, where the reader said that "the same one?" has no sense
([runs/pass-c/matcher-labels.tsv](runs/pass-c/matcher-labels.tsv)).
Judged: the cut gave a gap a thing and an id as it gave a function one,
because the parts had to tile the file. A blank gap is what lies between
two things, and has no identity. Not every gap is blank: by the examiner's
count over the reader's notes, the gaps that hold a section's or a file's
header in a comment were judged as things (7 of the 8 "same" by equal
text, 22 of the 46 by near-equal text). In the kept source 1,232 of the
2,458 parts are gaps. A cut for keeps would have no thing for a blank
gap, and would have to say where a header belongs: hung on the form after
it, it goes where that form goes.

Judged: which one is native depends on where the truth
lives. While git is the truth, the name is native: it is the only rule that
survives a trip through files with nothing kept on the side, and a rename
is a death and a birth. When the store is the truth, the thing's own id is
native and name and content are facts on it: the writer says which thing it
writes to, and no matcher has to guess. That ran once, in the trial: the
agent wrote to parts by their ids, and in its rename the function kept its
id. It was not one fact: 14 facts in 9 acts, 10 of them the function's
text and name and the text of each part that used the old name, and 4 a
fault of the bench (above). The id as content makes
a function a value and never a place, so none of the store's means that
work on places apply to it.

### "how smth I understand can be CRUD vs having pure code in data"

The session's reading of your two words: under "CRUD" the store holds the
fact and code is made from it; under "pure code in data" the store holds
the text. You let it stand by a yes to a list of defaults, so it is the
session's reading and no more. Your line begins "smth I understand", and
the session did not ask which things those are. This is the line of the
sheet that the night answered least.

Ran, the sort of the kept source's 1,160 definitions
([runs/pass-e/RESULT.md](runs/pass-e/RESULT.md)): 101 values, 4 computed
values, 14 tables with code inside, 1,041 computation. So **10.3% is data
by its form and 89.7% is computation.** By bytes computation with its
docstrings is 76.5% of the source and wiring (`ns` forms, mostly their
docstrings) 13.7%. The rule reads form and not meaning: written-out data
with no symbol and no call is a value, and written-out data that holds
function literals or the names of functions is a table. A second reader,
given the rule and 100 forms (all 14 tables among them) and not the
program's answers, agreed on 100 of 100 ([runs/rater/](runs/rater/));
that shows the rule is applied as a reader applies it, not that the rule
is the right reading of "CRUD".

Ran, where the changes went over the 96 commits
([runs/change-rate/RESULT.md](runs/change-rate/RESULT.md)):

| class | parts at the subject | changes | per 100 parts | prose only | code |
|---|---:|---:|---:|---:|---:|
| `ns` forms | 48 | 403 | 840 | 74.7% | 25.3% |
| values | 101 | 205 | 203 | 63.4% | 36.6% |
| tables | 14 | 85 | 607 | 17.6% | 75.3% |
| computation | 1,041 | 2,079 | 200 | 55.4% | 44.3% |

The most-changed parts: the `ns` form of `softland.store.act` (26 times,
once as code), the `ns` form of `record.rows` (21, 3 as code), `act/shapes`
(18, 16) and the declaration's `rule-checks` (18, 13). `store-keys` has 16
(10 as code), in sixth place with two others.

Part for part a table is changed three times as often as a function. Two
things are inside that factor, and the session had the first of them
wrong through two drafts.

A table is the larger thing, 1,532 bytes on average against 615, and a
larger part is changed more often: of each 100 functions under 200 bytes
that are alive when a commit arrives, the commit changes 1.5; of each 100
over 4,000 bytes, 12.5. The second draft divided each class's changes by
the bytes that the class holds
([runs/change-rate/by_byte.py](runs/change-rate/by_byte.py): tables 4.0
for each 1,000 bytes, computation 3.3, a factor of 1.2) and called that
"size taken out". The examiner's second read showed that it is not. The
division would be right only if changes rose in step with bytes, and they
rise far more slowly. What takes size out is to hold a table against
functions of its own size.

A table is also the older thing: 31 days in the mean at the subject
against a function's 20, so it has had longer in which to be changed
([runs/change-rate/by_age.py](runs/change-rate/by_age.py), counted at
22:07 with the guess written first; what it printed is
[by-age.txt](runs/change-rate/by-age.txt)). Of each 1,000 tables alive
when a commit arrives, the commit changes 87; of each 1,000 functions,
40. That is 2.2 times, where the count over the parts at the subject gave
3.0.

Both at once ([runs/change-rate/by_size.py](runs/change-rate/by_size.py),
counted at 22:20; what it printed is
[by-size.txt](runs/change-rate/by-size.txt)). Each part, at each commit
that it was alive for, is put in a band of its bytes at that time, and
the tables are held against what functions in the same bands had. **A
table is changed 1.5 times as often as a function of its size, and 2.0 to
2.1 times for changes of code alone.** Two cuts into bands give the same
1.47. Without the lives, on the parts as they stand at the subject, it is
1.8, and 2.3 for code; the examiner's own count, by a join on names that
reached 77 of the 85 changes, gave 2.0 to 2.2, and 2.6 to 3.0. Plain
values against functions of their size: 1.2. This count was made after
the examiner's numbers were known, so it is a check of them and no guess
of the session's. It rests on 14 tables and 85 changes, and two tables,
`act/shapes` and `rule-checks`, carry 36 of them.

A part's age itself shows nothing here: a function in its first week is
changed as often as one past its 30th day (42 and 40 of each 1,000 alive
at a commit), where the session had guessed twice as often. The reason is
in the dates. Of the 96 commits, 37 are from 6 to 16 October, none from
the month after, and 59 from 18 November on. So a part is of this burst
or of the last one, and only 6% of the part-commits lie between the 8th
and the 30th day. Two months are too short for age to say anything. The
other repositories cannot be held against age from what is kept: each
count there covers a window at the end of a history of years, and its
parts were born before the window.

The data by form all together (values, computed values, tables) is 9.7%
of the forms. It takes 10.6% of the 2,799 changes, and 11.4% of the 5,663
when parts added and removed are counted with them: about its share
either way. Computation takes 74% and 78%.

What the tenth is made of: the 119 definitions that are data by their
form, sorted by what their names say
([runs/pass-e/by-name.tsv](runs/pass-e/by-name.tsv), one row for each).
This sorting is the session's, by name, and not a reading of each one. It
has weak rows: `version`, `everyone` and `system` stand under "names" and
read like words of the model.

| what | definitions | bytes | for example |
|---|---:|---:|---|
| the model: rules, shapes, keys | 25, with 13 of the 14 tables | 25,737 | `act/shapes`, `store-keys`, `rule-checks` |
| the words the system says | 17 | 18,991 | `answers`, `could-nots`, `because` |
| limits | 28 | 6,069 | `max-facts`, `max-value-bytes` |
| named a default by the code itself | 7 | 6,636 | three maps called `default-numbers` |
| times: a wait, a cadence | 12 | 892 | `ping-ms`, `connect-ms` |
| names, patterns, ends of ranges | 30 | 3,812 | `cookie-name`, `token-pattern` |

Ran, what a change to these definitions is made of
([runs/row-changes/tables.md](runs/row-changes/tables.md)). This count was
added at 21:22, after the examiner found this line answered least, with a
guess written before it. The 140 changes of code to the definitions that
are data by their form, each sorted by what differs between the text
before and the text after. A row is one entry of a map, or one item of a
vector or a set.

| what changed | all 140 | the 75 to values | the 64 to tables |
|---|---:|---:|---:|
| rows added, removed or changed, all of them plain data | 73 | 65 | 8 |
| the same, where a changed row names a function | 17 | 1 | 16 |
| the same, where a changed row holds code | 39 | 1 | 38 |
| one plain value that is no collection | 5 | 4 | 0 |
| the fields inside the rows | 5 | 3 | 2 |
| the kind of the whole | 1 | 1 | 0 |

(One of the 140 is to a computed value.) What this count could and could
not have shown, as the examiner's second read made plain. A row is a
top-level entry, and whatever changes inside one, at any depth, makes it
a changed row. So a change to a written-out collection is a change of
rows unless the kind of the whole changes, or the set of the rows' key
names: the 129 of 140 follow from the rule. And a plain value has no
symbol and no call, so its rows after a change are plain: the 65 of 75
follow from the sort. What was open is the tables: 54 of their 64 changes
are to rows that hold code or name a function, and 8 to rows of plain
data. "Fields, 5" is a floor. The program sees a change of fields only
when the set of key names over all rows changes, and not when a field
changes its form. The examiner opened two commits that it missed: one
changed every argument in 11 rows of the command line's table from a
string to a call, together with the code that reads the table, and one
put a flag on ten rows at once. Both count as "rows". Of the 129, 70
touch more than one row.

The session's guess, before the run: plain values and plain rows at
least half (78 of 140: held, and nearly settled beforehand, since 75 of
the 140 were known to be to plain values); a changed row with code 30 to
40% (39 of 140, 28%: just under); fields or kind at most 15% (6 of 140:
held, as a floor); of the tables alone, a changed row with code at least
60% (38 of 64, 59%: just under). The builder read twelve of the 140 by
hand and agreed with all twelve. One of them shows the rule's weak side:
a key that is renamed counts as a row removed and a row added. Without
the three largest commits the shares hardly move.

Read: the code already keeps a number in one of three places. A limit of
the floor is a `def`, and a proof holds its number. A number "with its
default" stands in a map that the program which opens the store can
change: "An opener can give another at `open`" (the read path's nine
numbers, the runtime's fifteen). A lane's three settings (who may read
its acts whole, the lanes it builds on, the keys it marks) and every
permission are facts, written by acts (`src-store/MODEL.md`).

Judged, by who may change a thing and when the change takes effect:

1. **What the store declares about itself:** the model, the words, the
   limits: 70 of the 119 and four fifths of their bytes. Plain data in the
   code already, with code that reads it. Any of it could be made from
   facts at build. What of it could be read as facts at run is narrower
   than the first draft said, and is taken up under "What is yours to
   decide". Part for part the tables among them change most; the plain
   numbers among them changed only in their docstrings, once.
2. **What whoever runs a store sets:** the numbers with a default, the
   times. They guard a machine (how many watches one person may hold, how
   many sign-ins one address may post), so they are mostly not for those
   who use Softland to raise for themselves.
3. **What those who use Softland choose:** a lane's settings, who may do
   what. Facts already.
4. **Computation.** Not CRUD. Text in the store.

So in these trees "what can be CRUD" is mostly answered by the code as it
stands, and little is left to move. The session chose these trees (the
store and what stands next to it), and they are the floor by that choice.
What those who use Softland may want different sits in the tools around
the store and in the product above it (one of the 25 is the command line's
table of commands), and tonight did not look there.

Ran, three cases in which the store holds the fact and the code is made
from it ([runs/pass-e/RESULT.md](runs/pass-e/RESULT.md), part 2). For
each: the facts in a lane `model` over `base`; a maker, which is code
written for the case, reads them and writes the definition's text into
`work`, naming every fact that it read; then the tree out and the proofs.

| case | facts | the made text against the original | a change, as facts | what then happened |
|---|---:|---|---|---|
| the six limits | 23 | the same bytes, 6 of 6 | `max-facts` to 300: one fact replaced | 6 of 754 checks fail, the same six as when the text was changed |
| the store's keys, `store-keys` | 43 | the same bytes | "written again" of one key to false: one fact | 2 of 754 fail: who may write a setting had changed |
| the command line's `commands` | 185 | the same forms, not the same bytes (6,100 against 6,188) | a new command `whoami`: 7 facts | it ran from the tree out of the store and printed what `who` prints |

What did not become a fact, and stayed in the maker as code: the form of
a definition (`(def name "doc" value)`); the order of the entries inside
a map, and their padding; where a line breaks inside an entry, which is
the 88 bytes; and every piece of code inside a table. The commands'
`(value "e")` and `(run-id "id")` stay Clojure text in a value: "the store
holds them and knows nothing of them", in the builder's words.

Judged: the three cases work, and they show what "CRUD" gives and what it
costs. It gives a change that is one fact with a meaning (this limit, this
key, this command), where the change of text is a whole definition
written again. It costs a maker for each table, which is code that has to
live somewhere and be kept true; and it gives up the bytes, unless layout
becomes facts too. The second case shows one thing more: such a fact is
not a description. One fact changed what the gate does. A fact of that
kind needs the care that code gets.

Judged, the way this goes wrong: the more is moved into data, the more the
data needs conditions and the names of functions, until it is a second
language inside the first, and a worse one. Five of the fourteen tables
already hold function literals or names. A row that keeps Clojure text in a
fact is code as text again, at a smaller grain. To make such a row plain
data is to design a vocabulary for it, table by table.

Judged, on "smth I understand". Your line is about a thing that you
understand, and the session's rule was about brackets. The count of rows
measures the syntax of changes to written-out data, and of its numbers
only the tables' was open: what is in a changed row of a table is a
function or its name 54 of 64 times, so a record for such a row holds
code as text, or points at code. Plain rows are not enough either. In
the second case above, one plain fact of the store's keys changed who
may write a setting. Whether a thing can be created, read, updated and
deleted as records turns on whether whoever changes a row can foresee
what the change does, and that lies in the meaning and not in the form.
What the count cannot say: which of these things you understand, and
whether you would want to change them through anything but the code. It
is 140 changes, most of them to twenty definitions, in one repository,
and 116 of them in the store's own tree.

### "How do I optimise for building in softland"

Ran, the loop: the kept trees in a lane `base`, a lane `work` over it,
changes written in `work`, the tree brought out through both, the proofs
run in it ([runs/pass-d/RESULT.md](runs/pass-d/RESULT.md)).

- **The tree from the store builds.** 135 of 135 files with git's ids. The
  store's four pure proofs and the door's proof (Rama) give the same counts
  in it as in a clean checkout: 125, 754, 297, 75 and 292 passed, none
  failed.
- **Three changes, each one act, each seen by the proofs.** `max-facts`
  from 256 to 300: 6 of 754 checks fail, the ones that hold the limit's
  number. `next-stamp` made to give one more: 25 fail, and 2 of the
  permission proof's. A function added to `stamp.clj`: 1 fails, a check
  that counts that namespace's functions. Each was set back, and the tree
  was git's again.
- **A turn** (an act, the tree out, one proof), three times, measured
  twice. With the machine's load at 26 on four cores: the act 47 to 93
  ms; the whole tree 5 to 10 s (16 reads, 28,239 places); one file alone
  1.2 to 2.0 s (81 reads); the smallest proof 7 to 14 s; the three turns
  18.2, 14.3 and 18.9 s. With nothing else on the machine, at 22:00
  (builder 8; its own work raised the load to 1.6 to 3.1): the act 22 to
  24 ms; the whole tree 2.5 to 2.9 s; one file 0.6 to 0.9 s; the smallest
  proof 2.3 to 2.6 s; a turn 4.9 to 5.4 s. So most of the first set was
  the load. Of a quiet turn the act is under 1%, the proof and its JVM 44
  to 49%, and the rest is bringing the tree out of the store, a cost that
  files do not have. The session had guessed under 15 s with over 80% in
  JVM and proof: the first holds on a quiet machine, the second in
  neither set. The proof in these turns is the smallest of the store's
  and cannot see this change: it gives 125 and 0 at 256 and at 300. The
  proof that can see it took 5.7 to 7.6 s in a JVM of its own. In a JVM
  that stays up, loading the one changed namespace again took 0.04 s and
  the proof's checks 2.7 s, and they saw the change (6 failed, as they
  should). That was measured once and nothing was kept up after it: it is
  a number, not a tool.
- **One proof is nearly all of the whole check.** Each alone on the quiet
  machine, the store's four pure proofs took 1.6, 5.7, 2.2 and 272.7 s
  (builder 8). The 272.7 s are the read path's proof. Pass D's result
  page had said of it "tens of seconds on a quiet machine"; nobody had
  run it on one, and it was wrong. Timed test by test by the session
  ([slow-proof-times.txt](runs/pass-d/slow-proof-times.txt), the guess
  written first): three of its 22 tests take 246 of 258 s. Each of the
  three walks every order of the moves of a small world and holds each
  end against what a read asked once gives. The proof is slow because it
  is exhaustive, not because anything in it waits. That its time is the
  number of worlds was first only read from its text; the next point
  measures it. Every second here is this container's. The proof is yours
  and was not touched.
- **On 12 October that proof took nine seconds, and its page still says "a few
  seconds".** Read: the proofs' page says of the read path's pure proof "It
  takes a few seconds". A review set that sentence on 12 October from its own
  runs of 4 seconds, in place of "about a minute". The session read it only at
  22:58, after "four and a half minutes" stood at the head of this report, and
  the two do not agree. So the proof was run as it stood at ten earlier
  commits, each from a tree of that commit, alone on the quiet machine in this
  same container, the guess written first (guess 28;
  [slow-proof-history.txt](runs/pass-d/slow-proof-history.txt)). Ran, the
  whole command: 9 s on 12 October, 12 s on 16 October and on 21 November, 31
  s on 22 November, 84 s on 25 November, 315 s on 28 November, 314 s on 2
  December, and 252 s at the subject (258 and 273 s in the two runs before).
  Three more commits inside those days, the guess continued before their runs:
  87 s at the commit of 27 November, 20:16, 317 s at the one of 28 November,
  03:54, and 323 s at the one of 11:07. Of the 24 commits from the first of
  these to the second, the second alone changes the proof. One more was tried,
  the commit between them that brought the rights query into the source
  (01:26): the proof does not load there, since its helper names a function
  that the source no longer has (exit 1 after 2 s; [what it
  printed](runs/pass-d/history/7f75eee.does-not-load.txt)). Read from git, the
  same holds at the six commits on that line from 23:50 to 02:04, and the
  commit of 03:54 mends it. So for about four hours of that night's commits
  this proof could not be loaded, and the commit that brought it back is the
  one in which it became nearly four times as slow. That is the middle of a
  series made in one night; it is said as what the old trees gave, not as a
  fault of the series. So both numbers are right, each for its day. The
  container is not the reason, though it is about twice as slow as the
  review's machine was (9 s against 4 s at the same commit). The proof prints
  how many worlds each play of every order met, and its own counts say what
  happened in that step. With the same 67 checks,
  `every-order-of-the-callbacks` walked 86,601 worlds and then 448,200. A
  second test went from 17,905 to 225,135 with the same three checks, a third
  from 39,172 to 188,719 with the same five. A world costs what it did: 0.1 ms
  in the first test, 0.4 to 0.7 ms in the other two. So the time is the number
  of worlds, and the number is what jumped. Read, why: in that night's commits
  a read's rights in a lane became a query of their own (`lane-rights`), which
  can be in flight while everything else goes on, and the proof's player got
  two more kinds of move for it, the query served and its answer arrived.
  Every order of those among the other moves is a world. Nothing told anyone.
  No line of the page changed, every check passes as before, and no check
  holds a time or a number of worlds.
- **Three fifths of that proof's time is the store's read path, and two
  fifths the proof's own bookkeeping.** Ran once more at the subject
  with the JVM's sampler on, the guess written first (guess 29;
  [slow-proof-profile.txt](runs/pass-d/slow-proof-profile.txt)): 16,883
  samples of the thread that runs the tests, one for each 16 ms. The
  settings ask for one every 10 ms, so about a third of the ticks gave
  no sample; the collector's pauses are not the reason (2.9 s in all),
  the reason was not found, and the shares take the missing ticks to be
  like the others. Cut by
  where the proof calls into the store: 40.5% of the samples are under
  the store's `reading`, 18.1% under its other functions, 11.1% in the
  store's order of keys (`before?`) called straight from the proof, and
  30.1% in the proof's own code. The proof's player was making the next
  world in 73% of the samples, and in 21% it was looking a world up in
  its set of worlds seen. Read: `reading` says of itself "What a read
  wants now", and the proof calls it as the store's own `settle!` does,
  worked out from nothing in each step. The call to `before?` is the
  player's own work: its tables are sorted by the store's order, and to
  find a world in the set it compares two worlds table by table. So a
  world is dear for two reasons, and the largest single one is a
  function of the store. The session had guessed that the store's share
  would be the code that works out rights. It is not: 5% of the store's
  samples by the innermost frame, 39% counted as widely as it can be.
  What this says of a live read in the product is not known. A world of
  the proof has a handful of rows, and nothing was measured outside the
  proof.
- **Half of the commits cannot reach that proof.** A proof can be moved
  by a change only in a file that it loads, and what it loads is its
  `require`s and theirs ([reach.txt](runs/relations/reach.txt), counted
  from the kept `require` edges, the guess written first). The read
  path's proof loads 13 of the 48 source files, all of them the store's.
  The JVM, asked itself after the proof is required, names the same 13
  and the one helper of the proofs
  ([its list](runs/relations/loaded-by-the-slow-proof.txt)).
  Of the 96 commits, 47 change code in one of those; of the 76 since the
  proof was added, 32. For the others its four and a half minutes buy
  nothing. The count holds old commits against what the proof loads
  today, and it needs no store: the `ns` forms are in the files.
- **A read kept live works.** Two writes, each seen by two watches. The
  watch on one place got them 250 and 260 ms after the write, the watch on
  the whole lane 230 and 260 ms after. It pushes a place, not a file: to
  make one file again the program still reads the file's other parts.
- **Undo has no clean form.** Three ways to take a change of `work` back at
  one place: write the base's text again in `work` (it reads right, and
  the place is still `work`'s, so a later change of the base stays hidden
  behind it); retract in `work` (the place then holds nothing, the base's
  text does not come back, and the file could not be made:
  `:a-part-without-text`); read through `base` alone (drops every change
  of `work`, not one). The store has no fact that says "this lane holds
  nothing here, look below".
- **The second turn: three times yes.** A runtime was started from the
  tree that came out of the store, with that tree's own code on its
  classpath. Its store took the kept trees in (112 acts, all accepted,
  28,239 facts), and the tree that it gave back had git's ids, 135 of
  135. Since the first tree was already git's byte for byte, this could
  fail only in the starting (another folder, another classpath), and it
  did not. On its first run the program did not keep its lane's id and
  had to run again: the second time in the night that a lane could not be
  found again.

What was awkward in the loop, as the builder met it: a run is one sitting,
so each new program asks to be lent each lane again, and which lane is
`base` and which `work` is kept in a file outside the store; one file
needs one read and then one more for each of its parts; adding a function
needs an order number and a second fact (the file's count of parts) kept
true by hand; and the proofs are not partial, so one changed number takes
every proof, each in a fresh JVM. Half of a quiet turn is the proof and
its JVM, as it is with files; the other half is making the files, which a
store adds.

Ran, the trial: one agent with the store alone and one with files, the
same three tasks in the same words, one run each
([runs/trial/](runs/trial/); the tasks are
[TASKS.md](runs/trial/TASKS.md)). The store's agent had no file of the
code. It had a command line over the store, made by a builder that
evening: find the parts whose text matches, read a part, write a part,
bring the tree out, check it. A script over its transcript found that it
opened no file of the code (`opened.py`; neither the transcript nor what
the script printed is kept). A task counts as passed when the trial's
whole check passes on the agent's tree: a check for the task and the
store's four pure proofs. That check is the session's. It sees the kept
trees and nothing outside them.

| | the limit, 256 to 300 | a new command, `whoami` | a function renamed |
|---|---:|---:|---:|
| passed the trial's whole check | both | both | both |
| seconds from start to end: files | 695 | 653 | 788 |
| the same: store | 1,000 | 591 | 380 |
| of those, in the whole check or waiting for it: files | none (it ran the proofs itself, twice) | 333 | 317 |
| the same: store | 465 (142 waiting) | 448 (151 waiting) | 289 |
| tool calls: files, store | 54, 32 | 22, 14 | 17, 8 |
| characters given to the agent: files, store | 123,218; 133,230 | 48,216; 34,096 | 14,320; 8,646 |
| the store's agent: calls of its command line | 65 | 19 | 21 |
| its reads of the store, and the bytes they gave | 685; 31.6 MB | 149; 40.9 MB | 76; 10.3 MB |
| parts it read by id; facts it wrote, in acts | 30; 37 in 27 | 6; 4 in 4 | 9; 14 in 9 |
| files that differ from the start: files, store | 9, 9 | 2, 2 | 5, 6 |

The two clocks do not end at the same thing, and the second draft's "33
minutes each" was two numbers that happened to meet. From its first
start to its own last end the file agent took 2,005 s and the store's
agent 1,971 s. But the file agent's whole check for its first task was
asked in that last second, waited 318 s behind the other agent's, and
passed 2,619 s after its start. The store's agent's last whole check
passed 1,969 s after its start. Nor are the spans alike task by task. The
store's agent's 1,000 s for the first task hold 465 s of whole check and
waiting, and the file agent's 695 s hold none. The file agent's 653 s for
the second count from its second start and leave out 183 s of its first.
For the last 315 s of its 788 s on the third it was back on the second.
Its tool calls and characters for those two tasks are not clean either:
the script counts by the last start, and the two tasks ran into each
other. The second draft gave three ratios from these spans (1.4, 0.9 and
0.5); they compare unlike things and are gone.

The measures as the scripts printed them are kept
([measure-f.json](runs/trial/measure-f.json),
[measure-s.json](runs/trial/measure-s.json),
[bench-log-summary.txt](runs/trial/bench-log-summary.txt)). The two
transcripts that the first two were counted from are not kept: a transcript
holds the harness's own text beside the agent's, and that is not the
experiment's to put into a repository. So those two counts cannot be made
again from what is kept; the store agent's own log
([bench-log.edn](runs/trial/bench-log.edn)) can.

Read from the two trees ([runs/trial/diffs/](runs/trial/diffs/)): the two
agents made nearly the same changes. In the first task both raised
`max-act-bytes` to 22,118,400 and `:run-start-places` to 300 by their own
judgment, since the code's own words derive both from the limit. The
second task's changes are the same, line for line.

In the third the store's agent left a fault that the check cannot see.
It also renamed the keyword `:next-stamp` in the proofs'
`line_statements.clj`, "since a scan found no other reader of it" (its
account). There is a reader, outside the trees that were in the store:
the judge under `src/proposal/runtime-2026-11-21/`, which reads
`(:next-stamp resp)`, and the file's own docstring says that the form is
the judge's and that the namespace changes none of it. The file agent
left the keyword alone for that reason. The trial's check was written not
to count it. The examiner found this by reading. It is still read and not
run, and no run can show it today. The session ran the judge at 22:43 on
a tree with nothing changed, having guessed that it would pass there
(guess 26). It does not: its probe fails and 240 of its 240 histories
break at their first steps ([judge-run.txt](runs/trial/judge-run.txt)).
The same docstring says why, and the session had not read that far: the
judge's model is older than the store's act of six parts, and a run of 2
December failed in the same way. So nothing that passed before the trial
fails after it. The renamed keyword is one more thing to mend on the day
the judge is brought up to the store. It belongs to the arm and not to
the agent: what a search of the store does not find was taken as not
there, and the store held five trees of a repository that has more.

Both agents also changed proofs that the whole check never runs: the
door's and the module's in the first task, the command line's pure proof
in the second. Both say so in their accounts. The session ran the three
afterwards, on a tree with nothing changed and on each agent's tree, the
guess written first (guess 27;
[unrun-proofs.txt](runs/trial/unrun-proofs.txt)). All nine runs pass: 51
checks and none failed in the command line's pure proof, 292 and none in
the door's, 511 and none in the module's, the last two on Rama's
in-process cluster. Both agents had changed these proofs to the new
limit themselves, so a pass says that the changed proof and the changed
source agree through both gates: "an act of 300 facts is accepted, and
each fact is a row; one of 301 is refused" passed in both trees. It does
not say that every check that should have changed was changed.

What was not equal, so the times are no comparison of two ways of working:

- The session's wrapper for the checks did not parse until 20:40. The file
  agent could run no check in its first task, ran the four proofs itself
  (twice, after a slip of its own), and printed its end on that; the whole
  check ran later and passed. The store's agent's first start could run no
  check at all and was thrown away
  ([its account](runs/trial/account-s-first-try.md)).
- The runtime was killed for lack of memory at 20:32. The store's agent
  started again from nothing at 20:47, with a wrapper that worked and most
  builders finished. The file agent had worked since 20:24 beside the
  builders. The machine's load was not read for the trial; pass D's
  builder, at work that evening, read 10 to 15 for most of its pass and 26
  at its turns. The file agent left its second task while the runtime was
  down, did the third meanwhile, and came back; its 653 s count from its
  second start.
- One lock for the whole check: the store's agent waited 142 s and 151 s
  behind the file agent's checks.
- Each call of the store's command line is a new JVM of 6 to 16 s.
- In the first task the store's agent ran the trial's quick check on the
  untouched tree and used its list of 51 lines as "the best map of what
  depended on the number" (its account). A builder had made that list
  from reading every 255, 256 and 257 of the tree. The file agent had no
  working check in that task.
- One run each. A second run of either could differ by more than the two
  differ from each other.

What the trial shows, with that said. An agent can make small changes to
this code with no file in front of it, and the trial's check passes them.
It found what to change by a search of text over the store, by name, and
in the first task by the check's own list; it read 30, 6 and 9 parts by
id and wrote each back by id. Whether it is slower the run does not say:
the session's guess of "at least twice the time" has no answer. What it
paid for the reads that the store lacks: each search of text read the
whole lane, and over the three tasks its command line read 83 MB from the
store, and wrote 252 KB to it since each write sends a whole part, to
change a few kilobytes, in 105 calls that spent 193 s inside the store's
answers, not counting each call's JVM. What it asked for at the end
([its account](runs/trial/account-s.md)): a search narrowed by path or by
a pattern to leave out, a write to many parts in one call (the rename was
9 calls, the limit 27), and a way to run one proof.

What both waited on longest was the whole check: 650 of the file agent's
2,005 s, beside the proofs that it ran itself in the first task, and 909
of the store's agent's 1,971 s, or 1,202 with its waiting behind the
other's checks. Nearly all of a whole check is the read path's proof
(above). In the second and third tasks that proof loads none of the files
that were changed, so the session's own check made both agents wait four
and a half minutes and more on a proof that could not have been moved.

Two faults of the bench showed. Writing a markdown section back turned
its kind into plain lines with no name; 4 of the third task's 14 facts,
and 10 of the first's 37, are a kind and a name written again for that
reason. And the first task's tree lost the last newline of one README.
The store's trees also show what pass A's result had noted and the first
draft had not carried: a symbolic link comes out of the store as a plain
file that holds the link's path.

Ran, two writers on one file, six cases, beside git
([runs/two-writers/RESULT.md](runs/two-writers/RESULT.md)). "Shared" is one
lane that both write in; "a lane each" is read through both.

| case | git, by lines | git, a file for each part | shared, place empty | shared, place held | a lane each |
|---|---|---|---|---|---|
| 1 two functions far apart | merged | merged | both taken | both taken | both taken |
| 2 the same function | stops | stops | both taken; the first sent is lost, no word | the second sent is refused | both taken; the nearer lane is read, no word |
| 3 both add at the end | stops | merged (order in the names); stops (order in one file) | both taken; no fact decides the order | | both taken |
| 4 neighbours | merged | merged | both taken | both taken | both taken |
| 5 one renames, one calls the old name | merged, broken | merged, broken | broken | broken | broken |
| 6 the second names nothing | stops | stops | as 2 | the careless one is read in both orders: sent last, both are taken and it covers; sent first, the careful one is refused | as 2 |

Judged from the cells: what the grain alone gives is case 3. What is the
store's own is cases 2 and 6: a write that names no current fact becomes
current. Git protects a writer who does nothing; the store protects only a
writer who names what it read, and only inside one lane, and only where
the lane already holds the place (a fact of the base can be covered, never
replaced: `:replaced-fact-not-current`). In a fresh lane over a base both
writers said what they had read, in `:based-on`, and the first was still
lost with no word. Case 5 is beyond any store of text: the caller holds
the old name as text. Each case is one file and one run; cases 2, 3 and 6
also ran in the other order of sending.

Judged, an answer to your line as far as the night reaches. In the order
of what each would save:

1. **Nearly all of a checked change is the whole check, and nearly all of
   the whole check is one proof.** The read path's pure proof takes four
   and a half minutes in this container with nothing beside it (perhaps
   two on the machine of October's review), 246 s of it in three tests
   that walk every order of a small world. The other three pure proofs
   take ten seconds together. That cost is the same with files, and it was
   most of what both agents waited on in the trial. Three things follow,
   and none needs the store. First, which proofs a change can move is known
   from the `ns` forms: half of the 96 commits change no code in a file
   that the slow proof loads. And the proof itself is the first thing to
   look at; it is yours. It took 9 s on 12 October and 84 s on 25
   November, and its worlds multiplied five to thirteen times in the
   three days after, when a read's rights became a query of their own.
   Two small things would have made that a choice and not a drift, and
   the session's position is to do both. The page's sentence on its time
   is a claim about speed that no run holds, and the store tree's own
   page asks to keep such a claim apart from what a run printed: let it
   carry its date and machine, or go. And the proof already counts its
   worlds and prints them. A check that holds a ceiling on that count is
   exact, where a check that holds seconds is not, and it would have
   failed on the day the worlds multiplied; the price is that the number
   is changed by hand, in the same commit, whenever the played worlds
   are meant to grow. Last, and only named: where two moves do not
   touch the same thing their order cannot matter, and the model
   checkers' way of walking one order of such a pair (partial-order
   reduction; recalled, not read tonight) is the known answer outside
   the stack to worlds that multiply. Read: the player already meets a
   world once however many orders lead to it, since it keeps a set of
   the worlds seen. What such a way would spare is the worlds in
   between, where one of two such moves is made and the other not yet.
   One line that the proof prints at the subject gives their measure
   for one of its plays: the thirteen scenarios of what points at a
   thing met 2,019 worlds and came to 13 ends. Whether the player's
   moves are of that kind was not looked at. And that the order does
   not matter is the very thing this proof shows, so a proof that walks
   fewer worlds must show by other means why the ones left out cannot
   differ. The sampler says how much
   each could save. The player was making the next world in 73% of its
   samples and looking a world up in its set of worlds seen in 21%, and
   the store's own `reading`, worked out from nothing in each step,
   holds 40% of all. So fewer worlds saves the most. Whether a step
   needs all of a read's wants worked out again is a question about the
   read path's design and not about the proof. The session did not read
   that design tonight and holds no view on it; it names the question,
   and notes that an answer which keeps the last result is a cache, to
   which this repository's stop on caching applies. After the check
   comes what
   the store adds: of a turn of 5 s on a quiet machine, the act took a
   fortieth of a second, bringing the tree out of the store 2.5 to 2.9 s
   (which files do not cost), and starting a JVM to run one small check
   on it 2.3 to 2.6 s. Not built,
   and the session's guess for the next sheet: a process that stays up,
   holds the code, takes a changed part from a watch and loads it, and
   runs the proofs that load that part's file. Its pieces were each
   measured once tonight: the act 0.02 s, the push of the change to a
   watcher 0.23 to 0.26 s, the changed namespace loaded again 0.04 s, one
   proof's 754 checks 2.7 s. What joins them was not built. A finer
   choice, by who uses the changed part, would stand on the uses as
   stored facts; tonight those were wrong for 7 functions, and they are a
   cache to be examined first (below, under "Theirs"). The known trap of
   such a process is that it drifts from the code, so the whole build
   from the tree stays as the check that counts, as it is with files.
2. **Reads that code asks for and the store lacks:** a find by text, by
   the start of a path, by two keys at once; one file in one read. The
   trial's agent paid for the first: each find by text read the whole
   lane, and it read 83 MB from the store over three tasks to change a
   few kilobytes.
3. **For more than one writer:** design how both are kept and how the
   conflict is raised. You gave the direction on 27 November; it is C3 on
   the open page, and not designed. Until then a second writer in one
   lane is protected only where the lane already holds the place and the
   writer names the fact that it read; in a fresh lane over a base two
   writers are not told of each other at all. The first step is small and
   in Softland's own tools: the command line's `write` names nothing.
4. **Keep git as the place of truth until 2 and 3 are there.** Over files,
   the store gave tonight: who uses a thing as a read, two versions with
   no copy, a change pushed live, and work on parts with no file in front
   of the worker. It took away: a find by text, an undo, a file's mode,
   and git's merge of two changes that lie apart inside one function.

### "generalisation ... vs future work"

Judged: any import of anything answers six questions, and code is the easy
subject for two and the hard one for another.

1. **The cut:** what is one thing. (Code: a parser gives it exactly.)
2. **Identity over time:** what makes this thing the same thing tomorrow.
3. **Order:** where a thing stands among its neighbours, and who decides
   when two take one place.
4. **References:** what points at what, and whether that is said or
   computed.
5. **The way back out:** whether the old form can be made again. (Code: it
   can be checked by building, and it is not optional, since the tools
   want files.)
6. **Where the truth lives** while both forms exist.

Judged, what of the night carries over to things that are not code (an
outline, a paper, a graph of claims):

| what the night met with code | for anything else put into Softland |
|---|---|
| a blank between two things is no thing (the blank gaps); a header in a comment is one | the same for the blank between two paragraphs, and for a heading |
| three rules of identity, and a matcher that guesses | the same three, and worse: a paragraph has no name to match by. A thing that is born in the store never needs the matcher |
| order as a number failed with two writers | every list, outline and document has an order. The store has no rule for it, and the first two people who write in one outline will meet what the two writers met |
| what points at what is as good as the tool, where a tool knows the language | for prose it is said by the writer (a link) or guessed; where facts that can be computed live is the same question |
| the way back out is required, and a build checks it | needed only while another tool holds the truth. Nothing checks it as a build does |
| a part is coarser than a line | for prose a paragraph is the natural part, and nothing finer exists to compare with |

The line on order is the most general thing the night found. It is not
about code. Seen from the store it is the same lack as in the two-writer
cases: nothing lets a writer say "only if this place is still as I saw
it" about a place that it does not hold yet.

For code there may be a way round that prose does not have. In Clojure
the order of the forms in a file matters mostly where a definition must
stand before its use, so a file's order could be made from the uses and
not stored at all. Judged, not run; and a file made that way no longer
has git's bytes.

One more, from the last hour of the night, and it is about work and not
about code. What a check found and what it cost are facts about the act
that it checked. To learn when one proof became slow, the session made
ten old trees again and ran the proof in each. The proof had printed
its count of worlds at every run since October, and nothing kept a run's
word. If whoever runs a proof writes its counts and its time into the
lane as facts beside the act that it checked, "which act made this check
slow" is a read. By the root page a worker's events go into the log like
anyone's. Whether to keep them, and in which lane, is the choice of
whoever runs the proofs. Judged, not built.

All of this section is judged. Nothing that is not code was run tonight,
beyond markdown going in by its sections and coming back.

Ran, to see what of the counts is this repository's own: the same count
over the most recent commits of six public Clojure repositories
([runs/other-repos/RESULT.md](runs/other-repos/RESULT.md)).

| repository | commits | values and tables, of definitions | tables to computation, changes per part | the same, against functions of the tables' size | prose only, of changes to computation |
|---|---:|---:|---:|---:|---:|
| Softland | 96 | 10.3% | 3.0 (14 tables) | 1.8 (1.5 with each part's life counted) | 55.4% |
| ring | 45 | 5.6% | (1 table) | | 14.7%; 2.9% without the version text of its project files |
| next-jdbc | 37 | 7.0% | 0 (12 tables, none changed) | 0 | 13.6% |
| sci | 262 | 4.4% | 1.2 (10 tables) | 1.4 | 0.7% |
| malli | 59 | 1.8% | (8 tables, one change) | | 2.8% |
| clj-kondo | 153 | 5.5% | 3.2 (23 tables; two of them carry 21 of the 27 changes) | 0.6 | 2.9% |
| penpot | 300 | 15.5% | 1.2 (467 tables) | 1.7 to 1.8 | 1.7% |

The fifth column was counted at 22:20, after the examiner's second read
([runs/change-rate/by_size.py](runs/change-rate/by_size.py); each part's
bytes at each head are in the repository's `stock-parts.tsv.gz`). It
holds each table against the functions in its own band of bytes, on the
parts as they stand at the head: the other repositories' rows cover a
window and give no lives. For the tables, two cuts into bands move no
number by more than 0.1. The second draft had a column "byte for byte"
here (1.2, 0, 2.1, 0.4 and 1.4), from a division by bytes that takes
nothing out; [runs/other-repos/by_byte.py](runs/other-repos/by_byte.py)
still prints it. In clj-kondo a table is eight times the size of a
function, and six tables of over 4,000 bytes take 24 of the 27 changes;
held against the 26 functions of that size they are changed less often,
and by part they looked changed three times as often.

What is Softland's own: that so many of the changes to a function are
changes of its prose alone (55%, and 32% without the three largest
commits; elsewhere under 15%). Plain values: part for part they are
changed as often as computation in Softland and half as often or less
elsewhere, next-jdbc's single change apart. Against functions of their
own size it is 1.2 to 1.4 in Softland, 1.6 to 1.9 in penpot and 0.9 to
1.0 in clj-kondo, and no other repository has more than three changes to
plain values. What is shared, as far as six repositories can say: a small
share of the definitions is data by its form. Tables against functions of
their size: more often in three of the five that have ten tables or more
(1.4 to 1.8 times), less often in one, never in one. That is no general
sentence either way. The limits are real: four repositories with a rate
at all and few tables in three of them, windows from seven weeks to two
years, a rule that reads form and not meaning (it sees a little over
half of sci's code), and no row checked by hand.

## What the store refused, and what it lacks for this use

Each line: what was met, in which run, and the store's own word or source.
None of these is a fault of the store against its own page. They are what
this use asks of it. The first draft handed them to you unsorted. They are
not all yours, and after the second table they are sorted by whose each
is.

The store's own model page already says several of these plainly, under
"What cannot be got back" and "Not decided, and not built"
(`src-store/MODEL.md`): a fact that was replaced; every fact under one key
in one read; a computation over facts; keeping concurrent replacements of
one fact "to raise the conflict at read". The night met them in use.

**Refused, with the word:**

| what was sent | the answer | where |
|---|---|---|
| a value over 65,536 bytes (a whole file) | the gate: `:value-too-large`, 37 acts | pass B |
| a value with a run of over 65,536 characters and no blank | the wire, before any gate: `{:could-not :read-the-frame :why :a-token-too-long}` | a probe; no file of the subject met it |
| an act in a lane that names a fact of the lane's base in `:replaces` | the gate: `:replaced-fact-not-current` | two writers |
| a second write that names a fact which is no longer current | the gate: `:replaced-fact-not-current` | two writers |
| a read of what a party holds, with no lane named | the read path: `{:could-not :read-the-query :why :lanes-not-named-one-way :at :lanes}` | pass C |
| a range of more than 20,000 places | a word in place of an answer; the program cut the range in 16 | pass B |

**Not there, and what it cost tonight:**

| | what this use wanted | what the store has today | what it cost | where |
|---:|---|---|---|---|
| 1 | a value that is bytes | no value for bytes | 317 files, half of the repository's bytes, stayed outside | pass A |
| 2 | "write this unless the place holds something" | "A fact that names nothing to replace becomes current: the last in the lane's order wins" (the model page) | 67,858 reads before 25,386 facts when the id is the content; two parts with one order number; a covered fact lost with no word | pass C, two writers |
| 3 | to replace or take away a fact of the base from a lane above it | "a fact of the base can only be covered" (the model page) | a careful writer in a fresh lane is no better protected than a careless one | two writers |
| 4 | a check of what an act says it read | an act's `:based-on` "is what its maker says that it saw, and no gate checks it". A place's answer does not carry it; a second read, of the act at the fact's stamp, gives it to whoever may read the act whole | the one read that showed a clash (`raised` with `l1,l2`) showed it only because the builder's acts carried `:based-on`, which the command line's `write` does not put on an act | two writers |
| 5 | "the places that two lanes both hold" | `raised <thing> <key> --lanes a,b`, for one place that the asker already knows | a reader must know beforehand where to look | two writers |
| 6 | the tree as it was at a stamp | a table holds the current fact at each place | all 258 acts of a lane read in pages (all were accepted), and the 70 up to that commit's stamp applied in order, for one past tree | pass C |
| 7 | a change of more than 256 facts taken whole | an act is the unit taken whole, 256 facts at most | 40 to 46 of 97 commits were more than one act: a reader between two sees half a commit | pass C |
| 8 | "what nothing points at" | a read of what points at one thing | 1,043 reads and 18.4 s for the unused definitions of `src-store` (531 definitions); and the answer was wrong for 7 functions written with a `declare`, where the uses had joined the `declare` | cut C |
| 9 | find by text, or by the start of a path | reads by place, thing, range, and what points at a thing | the bench's `scan` and `files` read all of the lanes each time (16 reads, 28,239 places, 5.1 MB); the trial's agent did 11 such finds and read 83 MB from the store over its three tasks | the trial |
| 10 | a read that asks two keys at once | one key for each read | "the part named `max-facts` of this file" cannot be asked; the loop made ids from names to get round it | the loop |
| 11 | to find a lane again | `:held` reads one named lane; no read gives the lanes that a party holds a permission in | a lane whose id the program lost was lost, twice in the night; each run was made again | pass C, the second turn |
| 12 | an order for two parts with one order number | no rule | the file came out in two orders from two readers | two writers |
| 13 | a value for a regex | none | four values of the kept source are regexes | the sort |
| 14 | to take a covering fact away, so that the lane below shows again | a retract, which holds the place as "nothing here" | after a retract in the upper lane the file could not be made (`:a-part-without-text`); the only way back is to write the lower lane's text again | the loop |
| 15 | a file's mode | nothing: the session's program wrote no fact for it | git's 13 symbolic links come out as plain files that hold the link's path, and 22 files would lose their executable bit | pass A, the trial's trees |

By whose each is:

- **Rules of a gate, yours:** 2, 3, 4, 7 and 14. Each changes what a gate
  accepts or what a table holds, so the freeze named under "What is yours
  to decide" holds them once a first act is kept. 2, 3, 4 and 14 belong to
  one design with C3 of the open page (two writers). 7 is several acts
  taken or refused together, for which the standard word is a
  transaction; it is not on the open page. The second draft put it under
  C4, which is another thing: who may see a group smaller than a lane.
- **Kinds of value, yours:** 1 and 13. The form of a stored record.
- **Reads:** 5, 6, 8, 9, 10 and 11. A session may build a read; where one
  needs a new table, that table's form is the store's design. 6 is the
  read as of a stamp, which you put off on 14 October.
- **The writing tool's:** 12 and 15. The session's program chose an order
  number and wrote no mode; another cut could do otherwise on the store
  as it is. 12 is also 2 seen from the tool: no writer can say "only if
  this place is still empty".

Judged: lines 2 to 7 are one thing seen from several sides. The store's
unit of care is a place in one lane, guarded only when the writer names
what it read. Code asks for care across places (a rename), across lanes
(two agents), and across time (the tree as it was). The model page has
the keeping of concurrent replacements, "to raise the conflict at read",
under "Not decided, and not built", and the open page has it as C3, with
your direction of 27 November and no design. This use is a reason to
design it.

One thing about the model page itself. Its step 3 says that "no read gives
`:based-on` back", and its section "What cannot be got back" says that the
read of a lane's acts gives the act whole to whoever may read it whole.
The code agrees with the second: the command line's `raised` reads
`:based-on` that way. The first draft of this report quoted the first.

## The guesses

The session wrote twenty-nine guesses, each before its run (seven in the
procedure, twenty-two in the notebook). The outside view pointed out that
several could not fail. So each is marked here: **fixed** when the result
follows from how the store or git is specified, and **open** when it could
have come out otherwise. Only the open ones say anything about the
session's judgment.

| | the guess, short | kind | what ran | |
|---:|---|---|---|---|
| 1 | at least 99% of text files come back from parts; at most five forms over the limit | fixed; open | 3,551 of 3,551; two parts over, both data | held |
| 2 | at least 98% of Clojure files are cut by the parser | open | 809 of 814, 99.4% | held |
| 3 | the median commit writes 30 facts or fewer; the two rules within 10% without a move; a move costs the name rule over 20 times | open | 99 and 148 facts; 59 of 97 commits; 18.5 times | not held, all three |
| 4 | the tree from the store passes the same proofs; a turn under 15 s, over 80% of it JVM and proof | fixed; open | the same counts in five proofs; turns of 18.2, 14.3 and 18.9 s at a load of 26, 45 to 72% of them JVM and proof; on a quiet machine 4.9 to 5.4 s and 44 to 49% (row 22) | held; under 15 s on a quiet machine only; the share in neither set |
| 5 | 10 to 20% of definitions are values and tables; computation over 85% of the bytes | open | 10.3%; 76.5% of all bytes, 91.1% of the definitions' bytes | held at the edge; not held |
| 6 | 60% or more of the uses point outside | open | 59.0% from all of "kept" (60.4% with Java classes); 79.2% from the kept source alone | at the line |
| 7 | 70% or more of the program's lines know no format | open | 77.6%, by the session's own sorting of files | held, weakly |
| 8 | past trees by reads alone under the id as content; it writes 1.5 to 3 times the facts of an id of its own; some hundreds of reads a commit | fixed; open; open | yes; half as many; a median of 382 | held; not held; held |
| 9 | the second turn: three times yes | fixed, nearly: the first tree was already git's | three times yes | held (says little) |
| 10 | the six two-writer cases, cell by cell | fixed | every cell as guessed | (says nothing) |
| 11 | values and tables take 5 to 12% of the changes; tables at least twice computation; values less | open | 10.6 to 12.5%; 3.0 times part for part, and 1.5 to 1.8 against functions of their own size; equal | edge; held by part, not against size; not held |
| 12 | at least 30% of the changes to computation are prose only | open | 55.4%; 31.8% without the three largest commits | held |
| 13 | the trial: both finish; the store's agent takes at least twice the time; fewer bytes read on two tasks, more on one | open | both passed the trial's check in all three, and the store's agent renamed a keyword that a file outside the kept trees reads (no run shows it: guess 26); on time the run says nothing (unequal conditions, and the two clocks do not end at the same thing); characters given to the agent: more on the first task, fewer on the other two | held, as far as the check sees; no answer; held |
| 14 | a median commit's changed parts are under 15% of its files' bytes | open | 37.5% | not held |
| 15 | the diff 1.5 to 2.5 MB; whole files 5 to 9 times; parts 2 to 4 times; prose apart 55 to 75% of parts | open | 1.6 MB; 8.2; 3.5; 86% | one held, and the two ratios follow from it (their other halves were known); one not |
| 16 | other repositories: values and tables 5 to 15%; tables one to two times computation; prose only under 15% | open | three of six; two of the four with ten tables or more; six of six | partly; partly; held |
| 17 | git with a file for each part stops in case 2 alone, or in 2 and 3 with the order in one file | fixed | as guessed | (says nothing) |
| 18 | own merges: different files in at least 70%; the same part in at most three | open | 2 of 3 merges; 1 | not held; held; three merges are no rate |
| 19 | a second rater agrees on at least 90 of 100 | open | 100 of 100 | held |
| 20 | the matcher: 98, 95, 80 right of 100 by rung; at most 5 of 50 "new" had a part before | open | 50 of 50; (wrong question: 42 of 50 are gaps); 46 of 50; none | held; no answer; held; held |
| 21 | what a change to declared data is made of: plain values and plain rows at least half; code in a changed row 30 to 40%; fields or kind at most 15%; of the tables, code in a changed row at least 60% | open only in its last part: the first followed from the sort, and the third is a floor | 78 of 140; 39 of 140 (28%); 6 of 140; 38 of 64 (59%) | held (says little); just under; held, as a floor; just under |
| 22 | on a quiet machine: a turn 6 to 10 s, 55 to 75% of it JVM and proof; the whole tree 2 to 4 s, one file 0.5 to 1 s, the act under 100 ms; the proof that sees the change 15 to 40 s alone; in a JVM that stays up, under 8 s with all loaded again, under 2 s with the one namespace | open | 4.9 to 5.4 s, 44 to 49%; 2.5 to 2.9 s, 0.6 to 0.9 s, 22 to 24 ms; 5.7 to 7.6 s; 3.9 s; 2.7 s | not held (faster, and a smaller share); held, all three; not held (faster); held; not held |
| 23 | the change count held against age: a table is at least a quarter older than a function; tables against computation 2.0 to 2.9 by part and commit lived, 0.8 to 1.2 by byte; a function in its first week is changed at least twice as often as past its 30th day; past the 30th day tables at least 3 times computation, in the first week at most 2 | open | 31 against 20 days; 2.2; 1.1 (a division that takes no size out); 1.06 times; 2.4; 1.8 | held; held; held, and says nothing; not held; not held; held |
| 24 | at least 80% of the slow proof's time is in at most three of its tests | open | 246 of 258 s in three of 22 tests | held |
| 25 | the slow proof loads 40 to 60% of the 48 source files, all the store's; 50 to 70% of the 96 commits change code in a file that it loads; of the trial's tasks the first and third changed such a file and the second did not | open | 13 of 48, all the store's; 47 of 96; the first did, the second and third did not | not held (fewer); just under; held, held, not held |
| 26 | the judge's own run: on the untouched tree the probe passes and none of 240 histories breaks; the same with the file agent's third change; with the store agent's, at least 200 of 240 break a statement of the read by stamp | open | untouched: the probe fails and 240 of 240 break at their first steps, as the target's own docstring says of a run of 2 December, which the session had not read; the other two trees were not run through | not held; no answer; no answer |
| 27 | the proofs that the trial's check does not run, on the untouched tree and on each agent's: no check fails in the command line's pure proof, the door's (292 checks) or the module's; the module's takes two to six minutes; one in three that something fails in an agent's tree | open | 51, 292 and 511 checks and none failed, in all nine runs; the module's proof 86 to 93 s | held, held, held; not held (faster); nothing failed |
| 28 | the slow proof as it stood at earlier commits: under 20 s on 12 October, its largest test under 10 s; under 30 s on 21 November; at least 60 s on 22 November; at least double from there to the subject, the largest step on 2 December. Continued when the first runs were known: under 120 s at the commit of 27 November; at least 200 s at the first of 28 November; the next within 15% of the last of that day. Once more: at the commit between, where the rights query came into the source, some check fails | open; the continued parts were written knowing the first times | 9 s and 6.6 s; 12 s; 31 s; 31 to 252 s (258 s in the run that the guess knew), and the step is one night, 87 to 317 s; 87 s, 317 s, 323 s against 315 s; the proof does not load there, and no check ran | held; held; not held; held, and not held (the step is at 28 November, not 2 December); held, held, held; not held as written |
| 29 | where the slow proof's time goes, by the JVM's sampler: the innermost frame of Softland's is the store's source in at least half of the samples; of those, at least half in the code that works out rights; the frame at the top is Clojure's or Java's in at least 80%, and hashing and equality are under 20% | open | 69.7%, and 58.7% without the proof's own use of the store's order of keys; 5%, and 39% counted as widely as it can be; 81.8%; 26.4%, and the set of worlds seen 20.9% | held; not held; held; not held |

Counted over the open parts that have run: the session was right about how
much of the code is data by its form, how far the tools reach, and the
size of the diff; and wrong about almost every cost: facts for a commit,
which rule of identity is cheapest, how much of a file a commit touches,
what keeping the prose apart saves, and how often plain values change.
Late in the night it guessed a quiet machine too slow (a turn of 6 to 10
s ran in 5, a proof of 15 to 40 s in 6 to 8), and that age would matter
in the change count, which it did not. On how much slower an agent is
with the store alone its guess has no answer. Its sense of how the store
behaves was sound, and its sense of the quantities was not. Its knowledge
of what you had decided was not complete either: the examiner found two
entries of the store's Decisions sections that the first draft went
against, and a third that the second draft went against.

The last four guesses (26 to 29) showed one more thing. Twice the
session measured before it read what the repository says of the same
thing: the judge's own file says that its run fails, and the proofs'
page says how long the slow proof takes. Each was one search away, and
each would have changed the guess.

The expectation written before the count against functions of the same
size (1.4 to 1.7 with lives, 1.9 to 2.3 for code; it ran 1.47, and 2.04 to
2.09) is not in the table: the examiner's own numbers were known when it
was written, so it was no guess.

## What research could come of it

You asked to see how this is thought through, so here is the test the
session used, in plain words. A piece of research is three things: a
sentence that could have turned out false; a way of checking it that
someone else can repeat; and people outside the project who did not already
know the answer.

Tonight against that test:

- **Could it have turned out false?** The storage results could not. The
  two-writer table could not either: it follows from the store's model
  page. Most of the count of what a change is made of could not either:
  it follows from the count's own rule. The other counts could (where
  changes go, the prose, what stands in a changed row of a table, the
  merges, the trial's check), and several of the session's guesses about
  them did fail. But a count from one repository describes that
  repository.
- **Can someone repeat it?** Mostly. The commit, the program and the
  commands are in this folder, and each result file begins with how to
  make it again. Several results read inputs that lay in scratch; what was
  small was moved into the run folders at 21:20 (the uses, the builders'
  rows, the second rater's forms and answers). Not kept: the six clones of
  the other repositories (public, at the commits that each `run.edn`
  names), the two-writer trees, and the store itself.
- **Did people outside already know?** For most of it, probably yes, and
  the session cannot say more than "probably". The outside view lists
  thirty-five earlier works: code kept in a database and not in files,
  history at the grain of a function, reads through an ordered list of
  layers (its oldest row is from 1980, and uses the words "layers" and
  "contexts"). It could open no page from this container, so every row is
  a search summary or recalled. The session checked three by a search of
  its own: they exist and say that in kind. At 22:46 it set a reader on
  seven of the papers that the outside view names by number
  ([briefs/paper-reader.md](briefs/paper-reader.md)), and the reader could
  open none: this container's network refuses arxiv.org. **Nobody read a
  paper in full tonight, so nothing here may be called new.**

So, the kinds of thing that could come of it, with what each would take:

1. **Knowledge for building Softland. Yes, now, and it is the real yield.**
   The list of what the store lacks for this use, sorted by whose each is;
   the order of a kept run against the gate rules; that a blank gap is no
   thing; that a part is coarser than a line; that what changes in a row
   of the store's tables is code; who may change which of the code's
   data; that one proof is nearly all of the whole check, that half of
   the commits cannot reach it, and that it took a thirtieth of its
   present time on 12 October, when its page was last made true. None of
   it is research. All of it changes what gets built.
2. **A measurement: where do changes go, and what are they made of?** It
   needs only git, no store, no money, days of work. Of the first
   draft's sentence, "tables are changed several times as often as
   computation", less is left, and what is left still stands in part.
   Held against functions of their own size: 1.5 to 1.8 times in
   Softland (2.0 to 2.3 for changes of code), 1.4 and 1.7 to 1.8 in two
   of the four other repositories with ten tables or more, 0.6 in one,
   and no change to a table in one. That gives a sentence that could turn out
   false: "a table that holds code is changed about one and a half times
   as often as a function of its size". Four repositories with a rate,
   few tables in three of them, and one against, do not carry it. "A
   large share of changes are to prose alone" is Softland's own (under
   15% everywhere else). The count of what a change is made of is from
   one repository and 140 changes, and most of it follows from its own
   rule. What someone in that field would say first, in the examiner's
   words: "divide by size and age; your classes are syntax; fourteen
   tables." Size is now held, by bands, after a division by bytes that
   the second read took apart. Age is held for Softland and shows
   nothing in a code base of two months; the other repositories cannot be
   held against it from what is kept. The classes are still syntax, and
   the tables still fourteen. The session recalls that how comments and
   code change together has been studied for years in the field that
   mines repositories; it has not checked tonight. Worth a week only if a
   reading of that field finds the count by class of definition missing.
3. **A controlled comparison: the outside view's proposal.** Agents work
   at once on one code base. What differs between the arms is what a
   write is checked against: nothing; the file; git's lines; the
   definitions that the agent read. It has a sentence that could turn
   out false. The outside view expects "fewer false stops at the finer
   grain" and "no fewer misses", and says that "Either half failing
   would surprise"; as a claim, checking against the definitions that an
   agent read "removes X of the needless redoing at an equal rate of
   joint passes". The second draft said that it "predicts no direction
   and no size". That was wrong about the direction: the examiner's
   error first, and the session's for taking it over unread. What it
   lacks is the size, since X has no number. Its arms also mix a check at
   write, against what was read, with a merge after the fact (git's
   lines); and it has to say how a needless stop is told from a catch
   (the outside view's answer: tests that both changes must pass
   together). Four things from the outside view's own page that the first
   draft left out. "This study does not need this store. It tests an idea
   that the store happens to hold, and a reviewer will ask why Rama is in
   it." Its guess of the paid runs, "a few thousand to low tens of
   thousands of dollars", on top of six to ten weeks of building. Its
   threats: the tool surface changes with the arm, the tasks were made to
   conflict, the models change under the study, and the field publishes
   monthly. And three papers and one tool that it saw by title or
   abstract only, any of which "may already answer" the question in part.
   What tonight adds is one merge, and one of anything gives no rate. In
   it both sides changed 9 files in common and the same part in 7 of
   them, and git's lines stopped in 2. Those are files inside one pair of
   sides. A check stops a pair, and this pair is stopped by a check by
   file and by a check by part alike. The second draft read "against a
   large effect" out of it; one merge does not say that. Whether the five
   files that git merged with no word were wrong was not checked.
   Spending is yours alone, and the session does not ask for it.
4. **An essay on a system that holds its own source.** Not before the
   store has been the place of truth for real work for two or three
   months. Tonight one agent worked in it for half an hour.
5. **A benchmark. No.**
6. **The way of working itself:** a guess written before each run, a view
   from outside that sorts the guesses into those that could fail and
   those that could not, and an examiner set on the report. Worth keeping
   for the next sheet: the examiner found sixteen things after the
   session's own review had passed the report, and thirteen more in the
   second draft, three of them errors that it had brought in itself the
   first time. So an examiner's finding is a claim to be checked like any
   other, and the session took three unchecked. One night is no evidence
   for a method.

The session's position: do 1. Keep the two counting programs for 2; they
run on any Clojure repository. Let 3 follow the product, not lead it: how
two writers of one thing are kept and raised is not designed (C3 on the
open page), this night is a reason to design it, and a comparison of
grains is then the test of that design, which Softland needs whether or
not anyone writes it up. The examiner's judgment on "none": "'None' is
right, and not too modest."

**What would make the next sheet an experiment.** You asked what you should
help with. Tonight's sheet asks "what would it look like", and the honest
form of an answer to that is a description. A description was the right
product for this sheet. For a verdict, a sheet needs six more lines from
you, written before the run:

- one sentence that you believe and that could turn out false;
- what you would do differently if it did;
- against what it is compared (files, git, another design of the store);
- your own guess of the number;
- how many cases: one of anything gives no rate (tonight: one merge, one
  run of each agent, one repository);
- who checks the result, other than whoever built it.

You need not draft the sentences. Here are three, made from the whys of
your sheet, to pick from, change or throw out. The numbers in them are
the session's guesses and not findings. The examiner's second read went
through them, and what it found is said at each. Every one still lacks
two of the six lines, which only you can write: what you would do
differently, and who checks.

1. "An agent with the store alone gets small changes to Softland's code
   past the whole build, with nothing broken outside the trees it was
   given, as often as an agent with files, give or take two tasks in
   twenty, and in at most one and a half times the time from its start
   to the passing of its last check." Against: files. Cases: twenty
   tasks, three runs each, both agents under one load, with checks that
   neither wrote and neither can read. Tonight: 3 of 3 passed the trial's
   check for both; the store's agent left one fault outside the kept
   trees, which no run shows today; nothing on time. It tests the tool
   over the store as much as the store.
2. "Of the changes made in a month to the things I would call understood
   (you list them first: limits, keys, commands, whatever they are), at
   least 80% are a row added, removed or changed, with plain data in it."
   This one turns on your list and not on a run. For what the session's
   rule calls plain values it holds by what a plain value is; for the
   tables it fails tonight (8 of 64). It has nothing to be held against:
   a function has no rows.
3. "A change to one definition is checked by every proof that loads its
   file in under ten seconds, nine times in ten." This is a target for
   something not built, and as a sentence it is false today for the 13
   files that the read path's proof loads: that proof takes four and a
   half minutes. A process that stays up does not change that; the proof
   does. For the other files tonight's pieces (the changed namespace
   loaded again in 0.04 s, a proof's 754 checks in 2.7 s) say that it is
   within reach.

The second draft had a fourth sentence, on two writers. It is withdrawn.
The session held it false when it wrote it, which fails the first of the
six lines. Its second half was already false by the night's own case 5:
two parts of one file, which a check by file stops and a check by part
lets through, and the build is broken. And its numbers counted files
inside one pair of sides, where the sentence counts pairs.

The last hour's finding about the slow proof is no research either. That
the worlds of an exhaustive check multiply with each thing that can be
in flight is the textbook trouble of model checking, and its answers
are known outside this repository. What is Softland's own in it is only
where the word of a check could be kept: beside the act that it
checked, as facts (under the sheet's last line).

The procedure left a place for your guesses beside the session's. The
session's own were wrong often enough tonight to show what they are for.

## What tonight cannot show

- Whether working this way is better, for you or for agents. One agent did
  three small tasks in it, once, under conditions that were not equal.
- Anything about speed on a real cluster. Every time is from an in-process
  cluster on a four-core machine with up to six builders beside it, but
  for one set of turn times, one of proof times and the slow proof's
  history, taken with nothing beside them.
- What the slow proof takes on your machine. Every second of it here is
  this container's: four cores of a 2.3 GHz Xeon under a hypervisor. By
  the one comparison that the repository holds (a review's runs of 4 s
  in October, 9 s here at the same commit) this container is about twice
  as slow for it as that review's machine was; which machine that was,
  the review does not say. The ratios between commits do not depend on
  the machine.
- Whether that proof has to walk every order at its present size, and
  whether its moves are of the kind where the order of two cannot
  matter. The session read the player and did not judge it.
- What the store's `reading` costs a live read in the product. The
  sampler's two fifths are of a proof whose worlds hold a handful of
  rows, and nothing was sampled in the runtime. The profile is one run.
- Whether the key names and shapes are right. They were made in an hour to
  get the runs going.
- How often each two-writer case happens in real work, and whether what git
  merged with no word in the one real merge was wrong. The repository's own
  history gave one merge to look at.
- Whether an agent that learned on files does well in a store whose tools
  were made over years and not in an hour.
- Anything about what is not code. Nothing but code and markdown went in,
  and every stored shape was a file in pieces.
- Which things you understand and would want to change as records. Nobody
  asked you.
- Whether the store agent's renamed keyword breaks the judge that lies
  outside the kept trees. The judge's own run fails before any change,
  so no run shows it. The other proofs that the trial's check does not
  run (the door's, the module's, the command line's pure proof) were run
  afterwards and pass on both agents' trees.

## What is yours to decide

The session gives its position and the grounds, for you to turn. Nothing
here was built or written into a page of decisions. Each position was held
twice against the questions of the project's own review page
(`.claude/skills/design-pitfalls`): what do all the options take as given,
where does the leading one break on a hostile case, where does its
neighbour win, and whose choice is it. The session did that before the
examiner and changed four positions. The examiner did it again and found
six still standing on something not shown; its hostile case is given with
each. Its second read moved one more from "yours" to "theirs" (the names
of the keys) and found three words put on the wrong thing; each is said
where it stands. They are sorted by whose each is, as the root page asks:
yours (a rule of the store, one of the store's own forms, spending);
theirs (whoever writes code into a lane, with a default that Softland
owes them as data they can change); and what you have decided already.

Two small things from the last hour are in none of the three lists. By
the root page they are a session's own to do, and tonight's procedure
kept its hands off the store's tree: the sentence on time in the proofs'
page, which was true on 12 October, and a check that holds the slow
proof's own count of worlds. Both are under the sheet's fourth line, in
point 1 of the judged answer.

### Yours

1. **An order of three things: a kept run of this study, the gate rules
   that this study asks for, and the rules' edition.** You decided on 2
   December that experiments run in the live depot and that their logs
   are kept: "the whole value of experiments is the log of experiments so
   it can be evaluated in future as well its a study in of itself".
   Tonight was the exception you allowed. The first draft of this report
   said: run the program against your depot when you want the study kept
   there. It left out what the same day's Decisions hold, and the examiner
   found it. Entry 6, a session's pick on a question that you handed over,
   and yours to turn: "No gate rule changes after the first kept act until
   the way to mark the rules' edition is built." It names what the freeze
   holds back, "both kept in one lane" among them. The same section asks
   for your word on the end of a run "before the first kept act", and says
   of the machines, copies and backups for real data that whether the
   experiments' log is that data "was not checked". The session cannot see
   your depot. If no act has been kept yet, a kept run of this study would
   be the first, and it would freeze what this study asks of the gates: a
   write that holds only if the place is still empty, a check of what an
   act says it read, a way to uncover, and both kept in one lane. If acts
   are kept already, those four wait for the rules' edition as it is.
   Either way the rules' edition (A5 on the open page) comes before any of
   them. Position: build the way to mark the rules' edition first; then
   the gate rules; and keep this study's log when it can be kept without
   freezing what it asks for. A study that asks for changes to the gates
   is a poor first kept act of a store whose gates then may not change.
   Your own words when you handed the question over lean the same way:
   "what is pending on a5 that might require later on to fix it i would
   rather do it now". [RERUN.md](RERUN.md) says what a kept run would
   write and what has to change in the program first.
2. **Two writers of one thing: your direction, and no design.** On 27
   November (question 10 of the permissions page) a session proposed:
   "every act that replaces another names the act it was written from;
   the store takes both, nothing is refused and nothing is lost; which
   one shows as newest is worked out at read". Your answer, whole: "10.
   yeah its a question of permission conflict or permission leading to
   conflict these cases will be there and then i think they should be
   raiesed and decisions lay on that group or lane or whatever but we are
   not conflating in the system and making decision for them ofc we can
   have a defult ones." "The store takes both and raises the conflict" is
   that page's "Stands as" line, a session's reading. How both are kept is
   not designed: the open page has it as C3, "a design not made yet", with
   the form of a reference (C2), groups smaller than a lane (C4) and the
   rules' edition (A5) beside it, and the store's model page lists it
   under "Not decided, and not built". The first draft called it "decided,
   not built" in one place and "not decided" in another, and cited the
   open page nowhere. What the night gives whoever designs it:
   - What the store does today in its place. Where the second writer
     named what it read, it is refused (`:replaced-fact-not-current`).
     Where it named nothing, or the lane did not hold the place yet, both
     are taken and nothing is raised.
   - Inside a lane the log's own order says which fact was current when
     each act was decided, so "this fact became current over one that its
     act did not name" can be listed at read, with nothing new stored.
     That list is not yet a list of conflicts: the command line's `write`
     names nothing, so it would hold every plain rewrite by one writer.
     The first step is in Softland's own tools: a writer says what it
     read.
   - Across lanes it rests on what a writer says it read (`:based-on`).
     No gate checks that. A place's answer does not carry it; a second
     read, of the act at the fact's stamp, gives it to whoever may read
     the act whole. And `write` does not put it on an act. So across
     lanes a raise can only miss, it cannot refuse.
   - A raise at a place sees one place. Two of the six cases are not one
     place: both writers add at the end (case 3), and one renames what
     the other calls (case 5).
   - The grain. At the grain of a part the one real merge would have
     raised 7 of the 9 files that both sides changed; git raised 2; a
     check by file would raise 9. What is done about a raised one is
     theirs, as you said. Which grain raises follows from the cut being
     theirs; that step is the session's and not your word.
   - Your own frame in that answer is permission. The night looked at two
     writes at one place and did not take the permission side up.
3. **A read as of a stamp.** You said on 14 October: "time travel will do
   later". The night gives the "later" a first user: under two of the
   three rules of identity a past tree took every act of the lane, read
   and applied in order. Position: when it comes, three things that the
   night met belong to its design, and the examiner's hostile case showed
   the first two. A lane has an order and lanes have none among each other
   (the model page), and on 14 October you gave up one number for "as of"
   in every lane; so a tree that is read through `work` and `base` has no
   single "as of", it needs a stamp for each lane. A stamp inside a commit
   of several acts gives a tree that never was (40 to 46 of 97 commits
   were more than one act); so "as of" wants a place where a read may
   stand between whole groups of acts. That is a third job, beside who
   may see a group (C4 on the open page) and what is taken or refused
   together (lack 7). The second draft put your word "layer" and C4 on
   it, and it is neither. And what it reads from is the store's design,
   not tonight's.
4. **The floor's own tables, made from facts: possible at build, and not
   where to start.** The session first wrote that this is where "CRUD"
   pays first, because these are the most-changed parts. Neither half
   stands: the tenth takes a tenth of the changes, and the floor is what
   must hold when each fact is wrong. The first draft then said that at
   run the floor cannot be facts. That was too wide, and it went against
   your decision of 7 October (entry 5): "Each layer holds a copy of each
   grammar it uses; a gate reads on its own task". By that decision a
   key's grammar is a fact that a gate reads at run; the check is not
   built. What cannot be read from the store at run is narrower, in the
   root page's words: "what is needed before a first fact can be read".
   Which of the 70 definitions that the session's sort by name calls the
   store's description of itself are of that kind was not read, one by
   one. At build any of them can be made from facts, and then two things
   follow. Building the store needs a store, so a first copy stays a
   file. And whoever may write in that lane changes the floor's rule at
   the next build, so the facts need the review that code gets: in the
   second case of the night one fact changed who may write a setting.
   What is gained is a read and a history at the grain of a row.
   Position: do not start at the floor. Start where you pointed yourself,
   with a choice of those who use Softland that sits in code today, how
   the command line reads a bare word: "why is it being done in code and
   not code as data directly in softland?" (quoted on the review page, at
   its question 11). One default of one tool, kept as facts and read at
   run.
5. **A module of ours beside the store that makes facts from the log.**
   It is the third way under "theirs", 3 below, and the only one of the
   three that changes what stands beside the store. So it is yours.
6. **Spending on a comparison.** See "What research could come of it".
   The session does not ask for it.

### Theirs, with a default that Softland owes them

These are not rules of a gate: the store took every one of them tonight
unchanged. By the root page they belong to whoever uses the lane, and what
Softland owes is the means to choose and one default, kept as data in the
lane and not fixed in a tool's code. The positions are the session's for
that default, in Softland's own lanes.

1. **What makes a piece of code the same thing tomorrow.** The session
   first put this to you as a pick among three, then called it the choice
   of each tool. The examiner's hostile case breaks that too: two tools
   with two rules in one lane do not meet, since the uses that one writes
   point at ids that the other never made. So it is one choice for all
   the lanes that are read as one, shared by their writers and readers: a
   lane laid over someone else's base cannot choose alone. The second
   draft called it "a setting of the lane". That is the store's word for
   another thing: a lane's settings are three facts that only an owner
   may write, and a fourth would be a rule of a gate, yours, and held by
   the freeze. What is meant here is a fact that tools agree to read,
   which is theirs.
   The session's default where the store is the truth: an id of its own,
   given at birth, with the name and the text as facts on it. Its ground:
   it is the only rule under which a renamed function is still the same
   thing. That ran once, in the trial's third task: the function kept its
   id, and the rename was 14 facts in 9 acts: its text, its name, the text
   of each part that used the old name, and 4 facts that a fault of the
   bench wrote. No run shows this rule cheap.
   The replay with a matcher wrote the most facts of the three, by a
   fault that was counted and not mended; and a replay with ids given at
   birth cannot be made from git at all, since git does not say which
   thing a writer meant. Where it breaks: two writers who each add a
   function of one name get two things and no clash, where ids made from
   names would meet at one place; the store has no read for "two things of
   one name in one file"; a writer that sends its "add" again after a wait
   ran out must send the same id again, or it adds twice; and a writer
   that sends whole text and no id (an editor that saves a file, or delete
   and retype) brings the matcher back. Where a neighbour wins: while git
   is the truth, which is today, the id from the name wins, since no other
   id survives a trip through files, and a rename is then a death and a
   birth. For code that never changes once written (a library at one
   version) the id as content wins: it wrote the fewest facts (25,386
   against 47,748 and 67,835) and gives every past tree, and it gives up
   the place, so under it every writer meets every other at one head, as
   on a git branch.
2. **The prose apart: no, not at write.** The first draft said yes. The
   session's own review made it a setting of the cut, with a yes for
   Softland's own code. The examiner's hostile case turns it again:
   builder 4 told a change of prose from a change of code for all 2,799
   changes, from the two texts alone and with no split stored. That is
   the review page's question 5, a thing decided at write that can be
   drawn at read. Position now: no split at write; a reader with a parser
   draws it. What a stored split would add is one thing: "these words are
   older than this code", from the stamps of two current facts and with no
   reading of the history. It costs the way back out (the tool must know
   where a docstring sits in its form) and a second place where two
   writers are both taken, which is case 5's "merged, broken" at a smaller
   grain. It saves 14% of the bytes, as a count; no tree was brought back
   that way. The numbers under the yes were also softer than the first
   draft had them: 55% of the changes to computation are prose only over
   the whole window, 32% without three commits, and 24% of all changes in
   December; and the rule that finds a docstring took the version text of
   another repository's project files for prose.
3. **Where facts that can be computed live** (the uses, code made from a
   model, a proof's result). The session first wrote an either/or. It is
   a range, by who computes and where the result stands:
   - the reader, at read, with a tool outside (clj-kondo over the tree
     out). Nothing is stored and nothing is stale; each asking costs the
     tree out, 5 to 10 s tonight;
   - a tool that writes them as facts in a lane of its own, each act
     saying what it was made from. The three cases did this: each made
     text names every fact that it read, so a reader can tell stale from
     current by a second read. The trial's bench did it for the uses and
     said nothing of what they were made from. By the root page's word
     this is a cache, and the page's stop applies to Softland's own
     tools: a new session examines it before anyone builds on it;
   - a module beside the store that makes them from the log, as Rama
     makes any table. Current by how it is built. It puts a parser of one
     language next to a store that "computes nothing over what they say".
   Whose: someone who brings a language of their own has only the first
   two, so between those the choice is theirs, for each lane and each
   relation. The third is yours (5 above). Position for Softland's own
   code: the first, until the store is the place of truth for code; then
   the third for what many readers ask (who uses this); and never facts
   with no word on what they were made from.
4. **A blank between two things, and a header.** A blank gap gets no
   thing. A header in a comment is a thing, or hangs on the form after it
   and moves when that form moves: the cut's choice.
5. **The names of the keys.** `:file/path`, `:part/of`, `:part/order`,
   `:part/kind`, `:part/name`, `:part/text`, and `:ref/from`, `:ref/to`,
   `:ref/as` for the uses, were made in an hour to get runs going. The
   second draft put them under "yours", as "the form of a stored record"
   from the moment a log is kept, and proposed a prefix. The examiner's
   second read found that this goes against your decision of 28 November
   (entry 1): "A fact's key is an id: a readable keyword or a UUID", with
   its case, "you could define "priority" as a thing in your lane, with
   its own name and description, and use it as a key. Two people's
   "priority" would not clash, and renaming it touches no fact." So a key
   is a thing of the lane that uses it, and theirs. And "kept for good"
   cannot be what makes a form yours: the store forgets nothing, so every
   act sent to the live depot is kept for good. The session's default for
   Softland's own lanes: keys as things of the lane, with their names as
   facts on them, so that a rename touches no fact; a prefix on bare
   keywords is the lesser means. Order as a number between neighbours,
   which failed its first two-writer case, goes in as this experiment's
   shape and not as "the order". What is yours here is only whether this
   study's log is kept, which is the first thing under "Yours". Not sure,
   and the examiner says so too: the root page does not define "the form
   of a stored record". The reading here is that it means the store's own
   forms: the act, the fact, the `softland.store` keys.

### Decided already

Named so that nothing above reads as a new question.

- An experiment's log is kept for good (2 December, entry 1).
- "time travel will do later" (14 October).
- "What one gate puts in order is a lane"; "layer" stays your word, for a
  group of acts of any size (25 and 27 November).
- Each lane holds a copy of each grammar that it uses, and a gate reads it
  on its own task (7 October, entry 5). Not built.
- A fact's key is an id, a readable keyword or a UUID, and a lane may
  make a key a thing of its own (28 November, entry 1).

Not decided, and named here so that it is not read as decided: two
writers of one thing. Your sentence of 27 November is about conflicts
that come from permission, and it gives a direction. It stands under
"Yours", 2.

## Who did what, and where everything is

The session planned the runs, wrote every brief and every guess, judged
each result and wrote this report. Eight builders wrote and ran the
programs, each from a brief that is in [briefs/](briefs/), and none of them
committed. One outside view, one second rater and one labeller of the
matcher each saw only what their brief names. Two agents ran the trial. An
examiner was asked to break this report. Its sixteen findings are
[runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md), saved by the session
from its hand-back, word for word, since its own write was refused; the
notebook's entry "The examiner's findings, and what was done about each"
goes through them one by one. Its thirteen findings from a second read,
of the report as it stood at 22:00, are
[runs/examiner/FINDINGS-2.md](runs/examiner/FINDINGS-2.md), saved the same
way, and the notebook's entry "The examiner's second read, and what was
done about each" goes through those. The examiner did not see the turn's
times on a quiet machine, the slow proof test by test, the count of which
commits reach it, the counts by age and by size, the built page, or this
report as it stands now: nobody has tried to break those. Your limit on
sessions of the higher kind (at most two, for higher-level work only) was
kept: the outside view and the examiner. The second read was the
examiner's same session, asked again; no third was started.

After the third form was written, a builder held its numbers and the
page's against the kept outputs ([briefs/auditor.md](briefs/auditor.md)).
It handed back seven that did not agree. The session checked each
against its source, all seven stood, and all seven are changed (the
notebook, "The audit of the numbers"). None moves a finding. That is a
check of numbers against their sources. It is not an examination: it does
not ask whether a number means what the sentence around it says. A
second builder did the same at 23:38 for what went in after 22:40
([briefs/auditor-2.md](briefs/auditor-2.md);
[its reply](runs/audit-2/REPLY.md)). It handed back six things: two
times of the clock, one result worded two ways, one "five days" that is
four and a half, and two statements in the notebook that git
contradicts (a count of files, and which folders one commit changes).
All six stood and are changed, and none moves a finding (the notebook,
"The second audit of the numbers"). A reader was set on seven papers
and could open none ([briefs/paper-reader.md](briefs/paper-reader.md)).

What went wrong in the running, each in the notebook at its time: the
session guessed the clock several times in place of reading it; one
builder lost a lane's id; the kernel killed one runtime for lack of memory
at 20:32, which took the trial's store and one builder's lanes with it;
the session's own wrapper for the trial's checks did not parse until
20:40; the first draft of this report went against two entries of the
store's Decisions sections, which the examiner found; the session took
three of the examiner's findings into the second draft without checking
them, and each was wrong; and at 22:43 it guessed that the judge's run
passes on the untouched tree without having read the file that says it
does not, and then put the failure down to the container in a line to
you, which was wrong as well (the notebook, 22:54); it had the slow proof's
four and a half minutes for most of an hour before it read the proofs'
page, which says "a few seconds"; its program for the sampler's
stacks read five frames of each at first, which it saw before anything
was written from that count; and twice in the last hour it asked git
about part of a tree and wrote the answer as if for the whole, which
the second audit found. No result file was lost.
Before the first push the session rewrote its own unpushed commits once,
to take the names of models out of two files (the notebook, 21:04). The
last tree is the same; the two bundles sent before that hold the old
ids.

| what | where |
|---|---|
| the notebook, in order, with every guess before its run | [LOG.md](LOG.md) |
| the procedure, fixed before the first act | [PROTOCOL.md](PROTOCOL.md) |
| the page | [page/index.html](page/index.html), built by `page/build.py` |
| the program | `bin/x1`, `src/x1/`; how to call it: [src/CORE-READY.md](src/CORE-READY.md) |
| the census; in and back out | [runs/pass-a/](runs/pass-a/RESULT.md), [runs/pass-b/](runs/pass-b/RESULT.md) |
| the parser's cut; the sort and the three cases | [runs/cutter/](runs/cutter/RESULT.md), [runs/pass-e/](runs/pass-e/RESULT.md) |
| the uses; the uses as things in the store | [runs/relations/](runs/relations/RESULT.md), [runs/cut-c/](runs/cut-c/RESULT.md) |
| commits replayed three ways; the matcher judged blind | [runs/pass-c/](runs/pass-c/RESULT.md) |
| the loop; the turn's times on a quiet machine (its section 6b) | [runs/pass-d/](runs/pass-d/RESULT.md) |
| the slow proof, test by test; which commits can reach it | [runs/pass-d/slow-proof-times.txt](runs/pass-d/slow-proof-times.txt); [runs/relations/reach.txt](runs/relations/reach.txt), from `reach.py` beside it |
| the slow proof as it stood at ten earlier commits; where its time goes | [runs/pass-d/slow-proof-history.txt](runs/pass-d/slow-proof-history.txt), from `slow_proof_history.py` and [runs/pass-d/history/](runs/pass-d/history/); [runs/pass-d/slow-proof-profile.txt](runs/pass-d/slow-proof-profile.txt), from `slow_proof_profile.py` |
| what the slow proof loads, asked of the JVM | [runs/relations/loaded-by-the-slow-proof.txt](runs/relations/loaded-by-the-slow-proof.txt) |
| two writers | [runs/two-writers/](runs/two-writers/RESULT.md) |
| where the changes go; bytes by grain; the own merges | [runs/change-rate/](runs/change-rate/RESULT.md) |
| the change count held against age, and against functions of the same size | [by-age.txt](runs/change-rate/by-age.txt), [by-size.txt](runs/change-rate/by-size.txt), from `by_age.py` and `by_size.py` beside them |
| six other repositories | [runs/other-repos/](runs/other-repos/RESULT.md) |
| the trial | [runs/trial/](runs/trial/) |
| the judge's own run; the proofs that the trial's check leaves out | [runs/trial/judge-run.txt](runs/trial/judge-run.txt); [runs/trial/unrun-proofs.txt](runs/trial/unrun-proofs.txt) |
| the outside view | [runs/related-work/VIEW.md](runs/related-work/VIEW.md) |
| the night's acts as files | [runs/log/](runs/log/); the three replays' acts whole are an archive outside the repository, named in [runs/log/1/LANES.md](runs/log/1/LANES.md) |
| a run against your depot | [RERUN.md](RERUN.md) |
| what a change to declared data is made of | [runs/row-changes/](runs/row-changes/tables.md) |
| the second rater's forms and answers; the sort by name | [runs/rater/](runs/rater/), [runs/pass-e/by-name.tsv](runs/pass-e/by-name.tsv) |
| the examiner's findings, first and second read | [runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md), [runs/examiner/FINDINGS-2.md](runs/examiner/FINDINGS-2.md) |

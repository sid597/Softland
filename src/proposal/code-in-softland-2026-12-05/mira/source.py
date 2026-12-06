"""Experiment Sheet 1 as records in MIRA's schema: the authored part.

MIRA (mira.science) is a schema for research records: Question, Claim,
Evidence, Study, Protocol, Request, SourceDocument, and typed relations
between them. This file holds what a session wrote to put the night of
5 to 6 December 2026 into that form: the studies, the protocols, one
observation for each Evidence record with the file it rests on, the open
questions, the requests. `build.py` adds what the page already holds (the
claims that the account takes, the 29 guesses, the drafted sentences, the
proposals), checks all of it and writes the graph.

Nothing here is a new number. Every figure in an observation is on the
experiment's page (page/data.json) and `build.py` holds each against the file
that the record points at.

A record is made by whoever writes it, so every record names the session as
its maker. Sid's six lines are quoted word for word in six Question records;
nothing is signed as his.
"""

REPO = "https://github.com/sid597/softland"
COMMIT = "dd99dce258b6317217f2ab376456d36015d35b1d"
FOLDER = "src/proposal/code-in-softland-2026-12-05"
ART = f"{REPO}/blob/{COMMIT}/{FOLDER}/"
CREATED = "2026-12-06T09:30:00Z"

# ---------------------------------------------------------------- questions

SHEET = {
    "title": "Experiment Sheet - 1",
    "task": "Softland code in softland",
    "note": "By Sid, by hand, dated 23-11-26. The transcription is a session's (PROTOCOL.md).",
}

# The session's own, in a container of their own. Each is worded from the page.
OPEN = [
    ("o1", "Which things would Sid call understood, and want to change as records?",
     "The fourth line of the sheet turns on it, and nobody asked him. The first question for a next sheet."),
    ("o2", "What makes a piece of code the same thing tomorrow?",
     "Met under the third line of the sheet: its name, an id of its own, or its content. Whoever writes code into a lane chooses."),
    ("o3", "How are two writers of one thing kept, and how is the conflict raised?",
     "Met under the fifth line. Sid gave a direction on 27 November; no design exists."),
    ("o4", "What does code look like when it is grouped by anything but its file?",
     "Not run: every shape stored that night was a file in pieces."),
    ("o5", "Does what the night found hold for things that are not code?",
     "Not run: nothing but code and markdown went in."),
    ("o6", "Does the read path's proof have to walk every order at its present size?",
     "The session read its player and did not judge it. The proof is Sid's."),
    ("o7", "Is working with the store alone better than with files, for Sid or for agents?",
     "One agent did three small tasks in it, once, under conditions that were not equal."),
]

# Which further questions a claim addresses, beside the sheet's line of its section.
ALSO_ADDRESSES = {
    "t3.2": ["o2"], "t3.4": ["o2"], "g3": ["o2"], "g8": ["o2"], "g20": ["o2"],
    "t5.3": ["o3"], "t5.4": ["o3"], "t6.2": ["o3"], "g10": ["o3"], "g17": ["o3"], "g18": ["o3"],
    "t5.2": ["o7"], "g13": ["o7"], "h1": ["o7"],
    "h2": ["o1"],
}

# Where a claim of the account points at its own page, the pointer is worded
# so that the record stands alone: claim -> (the page's words, the record's).
REWORD = {
    "t2.2": ("(the third table above)", "(the third table of the account's page)"),
}

# The drafted sentences (page, "Three sentences drafted from the sheet's whys"):
# which line of the sheet each addresses.
DRAFTED_ADDRESS = {"h1": "q5", "h2": "q4", "h3": "q5"}

# The proposals (page, "What follows from it", the first four): all answer line 5.
# A claim may rest on other claims: which of the account's claims each rests on.
PROPOSAL_RESTS_ON = {
    "p1": ["t5.1"],
    "p2": ["t2.5"],
    "p3": ["t5.3", "t6.2"],
    "p4": ["t2.3", "t2.5", "t5.4"],
}

# ---------------------------------------------------------------- protocols

PROTOCOLS = [
    ("pr-procedure", "PROTOCOL.md", "The procedure, written before the first act",
     "The passes, the session's first seven guesses, and the rules of the run: where the store refuses a thing, that is a result; no cache; what was run, what was read and what is a session's judgment are kept apart."),
    ("pr-common", "briefs/common.md", "What every builder was told",
     "The rules that each builder worked under, and where its scratch and its results go."),
    ("pr-additions-1", "briefs/additions-1.md", "Additions of 19:50 UTC, after Sid's answer",
     "Three runs added once the first results were in: the id as content, the second turn, two writers on one file."),
    ("pr-additions-2", "briefs/additions-2.md", "Additions of 20:11 UTC, after the outside view",
     "Five runs added after an outside reader named the procedure's weak points: git with a file for each part, this repository's own merges, a second rater, other repositories, the matcher checked."),
    ("pr-builder-1", "briefs/builder-1.md", "Brief: the program's core, and passes A, B, cut C and C", ""),
    ("pr-builder-2", "briefs/builder-2.md", "Brief: the Clojure cutter, the sort, the relations, the loop, the three cases", ""),
    ("pr-builder-3", "briefs/builder-3.md", "Brief: two writers on one file", ""),
    ("pr-builder-4", "briefs/builder-4.md", "Brief: where the changes go (no store)", ""),
    ("pr-builder-5", "briefs/builder-5.md", "Brief: the bench for a trial, an agent that builds in the store", ""),
    ("pr-builder-6", "briefs/builder-6.md", "Brief: where the changes go, in other repositories", ""),
    ("pr-builder-7", "briefs/builder-7.md", "Brief: what a change to a declared thing is made of", ""),
    ("pr-builder-8", "briefs/builder-8.md", "Brief: the loop's turns again, on a quiet machine", ""),
    ("pr-rater", "briefs/rater.md", "Brief: a second rater for the sort", ""),
    ("pr-labeller", "briefs/labeller.md", "Brief: the labeller of the matcher", ""),
    ("pr-tasks", "runs/trial/TASKS.md", "The trial's three tasks", "The same words for both agents."),
    ("pr-examiner", "briefs/examiner.md", "Brief: the examiner", "Asked to break the report before its reader sees it."),
    ("pr-outside", "briefs/thinker-1.md", "Brief: a view of where the experiment sits in what is already known", ""),
    ("pr-auditor", "briefs/auditor.md", "Brief: the audit of the numbers", ""),
    ("pr-auditor-2", "briefs/auditor-2.md", "Brief: the second audit of the numbers", ""),
]

# ------------------------------------------------------------------ studies
# id, the files of its results (a record's base must be one of these or lie
# under one of them), title, what was run, the protocols it followed.

STUDIES = [
    ("s-census", ["runs/pass-a/"], "Pass A: the census",
     "Every tracked file of the repository at the subject commit (26937a0e), held against the store's limit on one value. No store.",
     ["pr-builder-1", "pr-procedure"]),
    ("s-in-out", ["runs/pass-b/"], "Pass B: in and back out",
     "Every file was sent into the store twice, once whole as the value of one fact and once cut into parts. A program that was given only the lane's id made the files again from reads, and each was held against git's id for it. One runtime on Rama's in-process cluster; each time is of one run.",
     ["pr-builder-1", "pr-procedure"]),
    ("s-cutter", ["runs/cutter/"], "The Clojure cutter, checked on the subject commit",
     "A parser cut every Clojure and EDN file tracked at the subject commit into named parts.",
     ["pr-builder-2", "pr-procedure"]),
    ("s-uses", ["runs/relations/RESULT.md", "runs/relations/summary.edn"], "The uses inside the kept trees",
     "clj-kondo's analysis run over the Clojure of the kept trees, brought out of git at the subject commit. No store.",
     ["pr-builder-2", "pr-procedure"]),
    ("s-uses-in", ["runs/cut-c/"], "Cut C: the uses, written into the store",
     "The uses that clj-kondo finds were written into the store as things and asked back by reads. An in-process cluster.",
     ["pr-builder-1", "pr-procedure"]),
    ("s-acts", ["runs/pass-c/"], "Pass C: commits as acts, under three rules of identity",
     "The 97 commits that touch the store and its proofs were replayed as acts three times: with the id made from the name, with an id of its own kept by a matcher, and with the content as the id. Each arm a run of its own on an in-process cluster.",
     ["pr-builder-1", "pr-additions-1", "pr-procedure"]),
    ("s-matcher", ["runs/pass-c/", "LOG.md"], "The matcher, judged by a reader that saw no rung",
     "200 rows of the matcher's work, drawn with a seed and labelled by one reader in one pass, who saw the rows and not the matcher's reasons.",
     ["pr-labeller", "pr-additions-2"]),
    ("s-sort", ["runs/pass-e/", "runs/change-rate/RESULT.md"], "Pass E, part 1: the sort",
     "Every top-level form of the kept source at the subject commit, sorted by its form into computation, values, tables with code inside and computed values. No store. The rule reads form and not meaning.",
     ["pr-builder-2", "pr-procedure"]),
    ("s-rater", ["runs/rater/", "LOG.md"], "A second rater for the sort",
     "A reader, given the rule and 100 forms and not the program's answers, sorted them by hand.",
     ["pr-rater", "pr-additions-2"]),
    ("s-cases", ["runs/pass-e/"], "Pass E, part 2: three definitions made from facts",
     "The six limits, the store's keys and the command line's commands were taken apart into facts in a lane of their own. A maker written for each case reads them and writes the definition's text. Three cases that the session chose.",
     ["pr-builder-2", "pr-procedure"]),
    ("s-loop", ["runs/pass-d/"], "Pass D: the loop",
     "The kept trees went into a lane called base, and a second lane, work, was laid over it. A change is an act in work; the tree is brought out through both lanes, and the store's proofs are run in it. Then a runtime was started from that tree and the code sent into it again. Rama's in-process cluster, with the machine under load.",
     ["pr-builder-2", "pr-additions-1", "pr-procedure"]),
    ("s-quiet", ["runs/pass-d/"], "The loop's turns again, on a quiet machine",
     "Three turns with nothing else on the machine, and the store's four pure proofs each alone. Every second is this container's.",
     ["pr-builder-8"]),
    ("s-proof-tests", ["runs/pass-d/"], "The read path's proof, timed test by test",
     "The clock read around each of its 22 tests, in one JVM, at the subject commit. A guess was written before the run.",
     ["pr-procedure"]),
    ("s-proof-history", ["runs/pass-d/"], "The read path's proof as it stood at earlier commits",
     "The proof run from a tree of each of eleven commits, 12 October to 3 December, alone on the quiet machine; the worlds that its plays met summed from the lines that the proof prints. A guess was written before each set of runs.",
     ["pr-procedure"]),
    ("s-proof-profile", ["runs/pass-d/"], "Where the read path's proof spends its time, by the JVM's sampler",
     "One more run at the subject commit with the sampler on. One run. A guess was written before it.",
     ["pr-procedure"]),
    ("s-reach", ["runs/relations/reach.txt"], "Which changes can reach the read path's proof",
     "A count over the kept require edges, the rows of the change count and git: which source files the proof loads, and which commits change code in one of them. No store. A guess was written before the count.",
     ["pr-procedure"]),
    ("s-two-writers", ["runs/two-writers/"], "Two writers on one file",
     "Two runs of one agent each read a part of one file, and then each wrote: six cases, each run once, beside what git does with the same two edits. A small pilot: it shows what happens in these six cases, not how often each happens.",
     ["pr-builder-3", "pr-additions-1", "pr-additions-2"]),
    ("s-changes", ["runs/change-rate/RESULT.md"], "Where the changes go: the change count by class",
     "From git alone: the changes of 96 commits to the kept source, by class of definition; what 90 commits would write into a store that only appends, by grain; and this repository's own merges. No store.",
     ["pr-builder-4", "pr-additions-2"]),
    ("s-age-size", ["runs/change-rate/by-age.txt", "runs/change-rate/by-size.txt"], "The change count held against age and size",
     "The same rows held against each part's life and against functions in six bands of bytes, in Softland and on the parts at the heads of the other repositories. Counted after the examiner's second read, with the examiner's own numbers known.",
     ["pr-procedure"]),
    ("s-rows", ["runs/row-changes/"], "What a change to declared data is made of",
     "The 140 changes of code to the definitions that are data by their form, each sorted by what differs between the text before and the text after. A guess was written before the count.",
     ["pr-builder-7"]),
    ("s-other", ["runs/other-repos/"], "The same count in six other repositories",
     "The change count run over the most recent commits of six public Clojure repositories. A first count: no row checked by hand.",
     ["pr-builder-6", "pr-additions-2"]),
    ("s-trial", ["runs/trial/", "LOG.md"], "The trial: one agent with the store alone, one with files",
     "The same three tasks in the same words, one run each. The store's agent had no file of the code: it had a command line over the store, made by a builder that evening. The conditions of the two runs were not equal.",
     ["pr-builder-5", "pr-tasks", "pr-additions-1"]),
    ("s-judge", ["runs/trial/"], "The judge's own run, and the proofs that the trial's check does not run",
     "Late in the night the session ran the judge on a tree with nothing changed, and the three proofs that the trial's whole check leaves out on that tree and on each agent's. A guess was written before each.",
     ["pr-procedure"]),
    ("s-format", ["LOG.md"], "The import program's lines, sorted by whether they know a format",
     "The session's own sorting of the program's files. A rough count: a file is sorted whole.",
     ["pr-procedure"]),
    ("s-examiner", ["runs/examiner/"], "The examiner's two reads of the report",
     "An examiner was asked to break the report before its reader saw it. It found sixteen things wrong or said too strongly in the first form and thirteen more in the second, three of them in what the session had taken over from its first read without checking. Nobody has tried to break the third form.",
     ["pr-examiner"]),
    ("s-outside", ["runs/related-work/"], "An outside view of where the experiment sits",
     "A reader with no part in the build, asked for a view and its grounds with no sight of the session's own. Its eleven weak points led to five more runs.",
     ["pr-outside"]),
    ("s-audit", ["runs/audit-2/", "LOG.md"], "The audits of the numbers",
     "A builder held the numbers of the report and the page against their files, and seven changed. A second held the last five additions against theirs and found six small things, all changed.",
     ["pr-auditor", "pr-auditor-2"]),
]

# Studies that a Request asks for. Not run.
PLANNED = [
    ("s-planned-agents", "Twenty tasks, three runs each, an agent with the store alone against one with files",
     "Not run. Both agents under one load, with checks that neither wrote and neither can read. It would test the tool over the store as much as the store."),
    ("s-planned-understood", "Sid's list of the things he calls understood, and a month of changes to them",
     "Not run. Sid lists the things first; the changes of a month to them are then sorted by what changed, as the count of rows was."),
]

# ----------------------------------------------------------------- evidence
# One observation each: (id, study, base file, the observation, the claim it
# speaks to, supports, opposes, note). The base is one file; `ALSO` names a
# second file that the check may read where an observation compares two.

E = []


def ev(id, study, base, text, about, sup=(), opp=(), note=""):
    E.append(dict(id=id, study=study, base=base, text=text, about=about,
                  sup=list(sup), opp=list(opp), note=note))


ALSO = {
    "e-chars": ["runs/trial/measure-f.json"],
}

# --- line 1: what it would look like
ev("e-one-file", "s-in-out", "runs/pass-b/one-file.edn",
   "One small file of the store's own source went in as five things: the file, and one for each top-level form and each gap between forms.",
   "t1.1", sup=["t1.1"])

# --- line 2: storing in a different way than files
ev("e-back", "s-in-out", "runs/pass-b/RESULT.md",
   "All 3,551 text files of the repository at the subject commit went into the store as 59,752 parts and were made again from reads, each with git's id for it.",
   "g1", sup=["g1", "t2.1"],
   note="It could hardly have failed: a cut that tiles a text gives the text back.")
ev("e-over", "s-cutter", "runs/cutter/RESULT.md",
   "In the kept trees 2 parts were over the store's limit of 65,536 bytes on one value, and both were data files of one form each.",
   "g1", sup=["g1"])
ev("e-whole", "s-in-out", "runs/pass-b/RESULT.md",
   "Sent whole, each file as the value of one fact, 3,296 of the 3,868 files came back: 17.9% of the bytes.",
   "t2.5", sup=["t2.5"])
ev("e-nontext", "s-census", "runs/pass-a/RESULT.md",
   "317 files were not text and stayed outside the store, which has no value for bytes: half of the repository's bytes.",
   "t2.5", sup=["t2.5"])
ev("e-modes", "s-audit", "LOG.md",
   "The program wrote no fact for a file's mode: at the subject commit git has 13 symbolic links and 22 files with its executable mode.",
   "t2.5", sup=["t2.5"],
   note="Counted by the session from git's tree and again in the audit, with git ls-tree. One of the links is in the kept trees, and it came out of the store as a plain file that holds the link's path.")
ev("e-second", "s-loop", "runs/pass-d/RESULT.md",
   "A runtime started from the tree that came out of the store took the kept trees in as 112 acts and gave back git's id for 135 of 135 files.",
   "g9", sup=["g9", "t2.1"],
   note="Could hardly fail: the first tree was already git's.")
ev("e-proofs", "s-loop", "runs/pass-d/RESULT.md",
   "The tree brought out of the store passed the store's four pure proofs and the door's proof with the same counts as a clean checkout: 125, 754, 297, 75 and 292 checks passed, and none failed.",
   "g4", sup=["g4", "t2.1"],
   note="This part of guess 4 could not fail.")
ev("e-share", "s-changes", "runs/change-rate/RESULT.md",
   "At the median of 90 commits, a commit's changed parts were 37.5% of its changed files' bytes.",
   "g14", sup=["t2.4"], opp=["g14"])
ev("e-diff", "s-changes", "runs/change-rate/RESULT.md",
   "Over the 90 commits git's patches added 1.6 MB of lines.",
   "g15", sup=["g15"])
ev("e-files", "s-changes", "runs/change-rate/RESULT.md",
   "Each changed file written again whole came to 13.2 MB, 8.2 times the added lines.",
   "g15", sup=["g15"], note="Follows from the size of the diff.")
ev("e-parts", "s-changes", "runs/change-rate/RESULT.md",
   "Each changed part written again whole came to 5.7 MB, 3.5 times the added lines.",
   "g15", sup=["g15", "t2.4"], note="Follows from the size of the diff.")
ev("e-apart", "s-changes", "runs/change-rate/RESULT.md",
   "With the docstring as a fact of its own the parts came to 4.9 MB, 86% of the 5.7 MB.",
   "g15", sup=["t2.4"], opp=["g15"])
ev("e-onefact", "s-loop", "runs/pass-d/RESULT.md",
   "The limit max-facts went from 256 to 300 in one act, answered in 282 ms.",
   "t2.3", sup=["t2.3"])
ev("e-users", "s-uses-in", "runs/cut-c/RESULT.md",
   "The four users of next-stamp were found in 16 reads and 0.31 s.",
   "t2.3", sup=["t2.3"])
ev("e-lanes", "s-loop", "runs/pass-d/RESULT.md",
   "With a lane called work laid over a lane called base, the store held two versions of the code at once, and what the two share was stored once.",
   "t2.3", sup=["t2.3"])
ev("e-acts", "s-acts", "runs/pass-c/RESULT.md",
   "Under the store's limit on the facts of one act, 40 of the 97 commits were more than one act with the id made from the name, 46 with an id of its own and 31 with the content as the id.",
   "t2.5", sup=["t2.5"], note="The page gives the first two, as 40 to 46.")
ev("e-reads", "s-acts", "runs/pass-c/RESULT.md",
   "With the content as the id, the replay made 67,858 reads before its 25,386 facts, since the store has no write that holds only if the place is empty.",
   "t2.5", sup=["t2.5"])
ev("e-past", "s-acts", "runs/pass-c/RESULT.md",
   "To make one past tree, all 258 acts of a lane were read and the 70 up to that commit's stamp applied in order.",
   "t2.5", sup=["t2.5"])
ev("e-unused", "s-uses-in", "runs/cut-c/RESULT.md",
   "Asking which definitions of the store's tree nothing uses took 1,043 reads and 18.4 s.",
   "t2.5", sup=["t2.5"])
ev("e-find", "s-trial", "runs/trial/BENCH-READY.md",
   "Each find by text read all of the lanes, since the store has no read by text: 16 reads, 28,239 places, 5.1 MB.",
   "t2.5", sup=["t2.5"])
ev("e-83", "s-trial", "runs/trial/bench-log-summary.txt",
   "Over the three tasks the store's agent made 105 calls of its command line, read 83 MB from the store and wrote 252 KB to it, to change a few kilobytes.",
   "t2.5", sup=["t2.5"])
ev("e-retract", "s-loop", "runs/pass-d/RESULT.md",
   "A retract in the upper lane held the place as nothing: the base's text did not come back, and the file could not be made.",
   "t2.5", sup=["t2.5"])

# --- line 3: how far file to DB extraction can work
ev("e-cut", "s-cutter", "runs/cutter/RESULT.md",
   "A parser cut 809 of the 814 Clojure and EDN files tracked at the subject commit into named parts.",
   "g2", sup=["g2", "t3.1"])
ev("e-uses", "s-uses", "runs/relations/RESULT.md",
   "clj-kondo's analysis of the kept trees gave 70,109 uses on 30,133 edges.",
   "t3.1", sup=["t3.1"])
ev("e-out-all", "s-uses", "runs/relations/RESULT.md",
   "From all of the kept trees, proofs included, 59.0% of the uses pointed outside them.",
   "g6", note="At the line of the guess (60% or more).")
ev("e-out-src", "s-uses", "runs/relations/RESULT.md",
   "From the kept source alone, 79.2% of the uses pointed outside it.",
   "g6", note="The same count over a narrower scope.")
ev("e-declare", "s-uses-in", "runs/cut-c/RESULT.md",
   "For 7 functions written with a declare the uses joined the declare, so the store's answer to which definitions nothing uses was 20 where the tool's own file says 13.",
   "t3.1", sup=["t3.1"])
ev("e-median", "s-acts", "runs/pass-c/RESULT.md",
   "Replayed as acts, the median of the 97 commits wrote 99 facts with the id made from the name, 148 with an id of its own kept by a matcher, and 72 with the content as the id.",
   "g3", sup=["t3.2"], opp=["g3", "g8"],
   note="Guess 3 had 30 facts or fewer. Guess 8 had the content rule at 1.5 to 3 times the facts of the id of its own.")
ev("e-move", "s-acts", "runs/pass-c/RESULT.md",
   "A commit that moves 13 files wrote 3,689 facts with the id made from the name and 199 with an id of its own.",
   "g3", sup=["t3.2"], opp=["g3"],
   note="18.5 times, where guess 3 had more than 20 times.")
ev("e-totals", "s-acts", "runs/pass-c/RESULT.md",
   "Over the 97 commits the three rules wrote 47,748, 67,835 and 25,386 facts: the id of its own wrote the most.",
   "t3.2", sup=["t3.2"])
ev("e-rename", "s-acts", "runs/pass-c/RESULT.md",
   "A word renamed through the tree cost 371 facts with the id made from the name, 780 with an id of its own and 502 with the content as the id.",
   "t3.2", sup=["t3.2"])
ev("e-reads-alone", "s-acts", "runs/pass-c/RESULT.md",
   "With the content as the id a past tree was made by reads alone.",
   "g8", sup=["g8"], note="This half of the guess could not fail.")
ev("e-rung1", "s-matcher", "LOG.md",
   "A reader who saw no rung judged the matcher right in 50 of 50 rows that it had matched by kind and name in the file.",
   "g20", sup=["g20"])
ev("e-rung3", "s-matcher", "LOG.md",
   "The same reader judged it right in 46 of 50 rows that it had matched by near-equal text.",
   "g20", sup=["g20"])
ev("e-rung2", "s-matcher", "LOG.md",
   "Of 50 rows matched by equal text, 42 were gaps between forms, for which the question of the same thing has no sense.",
   "g20", sup=["t3.3"], note="Guess 20 asked the wrong question here.")
ev("e-gaps", "s-sort", "runs/pass-e/summary.edn",
   "1,232 of the 2,458 parts of the kept source were gaps between forms.",
   "t3.3", sup=["t3.3"])
ev("e-gapcost", "s-acts", "runs/pass-c/RESULT.md",
   "The matcher matched blank gaps by equal text 29,816 times, and 25,930 of the 36,452 replacing facts of that rule were order numbers.",
   "t3.3", sup=["t3.3", "t3.2"])
ev("e-kept-id", "s-trial", "runs/trial/bench-log-summary.txt",
   "In the trial the function that the store's agent renamed kept its id.",
   "t3.4", sup=["t3.4"])

# --- line 4: CRUD against pure code in data
ev("e-data-share", "s-sort", "runs/pass-e/RESULT.md",
   "Of the 1,160 definitions of the kept source, 10.3% were values and tables by their form.",
   "g5", sup=["g5"], note="At the edge of the guess (10 to 20%).")
ev("e-bytes", "s-sort", "runs/pass-e/RESULT.md",
   "Computation with its docstrings was 76.5% of the bytes.",
   "g5", opp=["g5"])
ev("e-rater", "s-rater", "LOG.md",
   "A second reader, given the rule and 100 forms and not the program's answers, agreed with the program on 100 of 100.",
   "g19", sup=["g19"],
   note="It shows that the rule is applied as a reader applies it, and not that it is the right reading of CRUD.")
ev("e-take", "s-changes", "runs/change-rate/RESULT.md",
   "Data by form took 10.6% of the changed parts, and 11.4% of all changes when parts added and removed are counted too.",
   "g11", note="The guess was 5 to 12%. A third count, over the changes to definitions alone, gives 12.5% and is in the notebook only: the account's page calls it the edge.")
ev("e-3x", "s-changes", "runs/change-rate/RESULT.md",
   "Part for part, the 14 tables with code inside were changed 607 times for each 100 parts and computation 200 times.",
   "g11", sup=["g11", "t4.1"], note="3.0 times.")
ev("e-size", "s-age-size", "runs/change-rate/by-size.txt",
   "Held against functions of its own size a table was changed 1.8 times as often, and 1.5 times with each part's life counted as well.",
   "t4.1", sup=["t4.1"], opp=["g11"],
   note="Guess 11 had tables at least twice computation.")
ev("e-values", "s-changes", "runs/change-rate/RESULT.md",
   "Plain values were changed 203 times for each 100 parts, and computation 200 times.",
   "g11", opp=["g11"], note="The guess had values changed less often.")
ev("e-two-tables", "s-changes", "runs/change-rate/RESULT.md",
   "Two of the 14 tables carried 36 of their 85 changes.",
   "t4.1", note="The rate rests on few tables.")
ev("e-prose", "s-changes", "runs/change-rate/RESULT.md",
   "Of the changes to computation, 55.4% touched only the docstring.",
   "g12", sup=["g12", "t6.3"])
ev("e-prose-without", "s-changes", "runs/change-rate/RESULT.md",
   "Without the three largest commits, 31.8% of the changes to computation touched only the docstring.",
   "g12", sup=["g12", "t6.3"], note="Guess 12 was at least 30%.")
ev("e-older", "s-age-size", "runs/change-rate/by-age.txt",
   "A table was the older thing: 31 days against 20 for a function.",
   "g23", sup=["g23"])
ev("e-lived", "s-age-size", "runs/change-rate/by-age.txt",
   "For each commit that a part was alive, tables were changed 2.2 times as often as computation.",
   "g23", sup=["g23"])
ev("e-bybyte", "s-age-size", "runs/change-rate/by-age.txt",
   "Divided by bytes the ratio was 1.1.",
   "g23", sup=["g23"], note="Held, and it says nothing: a division by bytes takes no size out.")
ev("e-week", "s-age-size", "runs/change-rate/by-age.txt",
   "A function in its first week was changed 1.06 times as often as one past its 30th day.",
   "g23", opp=["g23"], note="The guess was at least twice as often.")
ev("e-past30", "s-age-size", "runs/change-rate/by-age.txt",
   "Past the 30th day tables were changed 2.4 times as often as computation.",
   "g23", opp=["g23"], note="The guess was at least 3 times.")
ev("e-first", "s-age-size", "runs/change-rate/by-age.txt",
   "In the first week tables were changed 1.8 times as often as computation.",
   "g23", sup=["g23"])
ev("e-plain", "s-rows", "runs/row-changes/tables.md",
   "Of the 140 changes of code to the data by form, 78 changed plain values and plain rows.",
   "g21", sup=["g21"], note="Nearly settled beforehand by the count's own rule.")
ev("e-rowcode", "s-rows", "runs/row-changes/tables.md",
   "39 of the 140 changed code in a row.",
   "g21", opp=["g21"], note="28%, just under the guess (30 to 40%).")
ev("e-fields", "s-rows", "runs/row-changes/tables.md",
   "6 of the 140 changed the rows' fields or the kind of the whole.",
   "g21", sup=["g21"], note="A floor: the program sees a change of fields only when the set of key names over all rows changes.")
ev("e-tablecode", "s-rows", "runs/row-changes/tables.md",
   "Of the 64 changes to the tables, 38 changed code in a row.",
   "g21", opp=["g21"], note="59%, just under the guess (at least 60%).")
ev("e-54", "s-rows", "runs/row-changes/tables.md",
   "Of the 64 changes of code to the tables, 54 changed rows that hold code or name a function, and 8 changed rows of plain data.",
   "t4.2", sup=["t4.2"], opp=["h2"])
ev("e-made", "s-cases", "runs/pass-e/RESULT.md",
   "Three definitions were made from facts: the six limits from 23 facts and the store's keys from 43 came back as the same bytes, and the command line's commands from 185 as the same forms.",
   "t4.3", sup=["t4.3"])
ev("e-change-facts", "s-cases", "runs/pass-e/RESULT.md",
   "A change was one fact in the first case, one fact in the second, and 7 facts for a new command in the third.",
   "t4.3", sup=["t4.3"])
ev("e-setting", "s-cases", "runs/pass-e/RESULT.md",
   "In the second case one plain fact of the store's keys changed who may write a setting, and 2 of 754 checks failed.",
   "t4.4", sup=["t4.4"])

# --- line 5: optimising for building in Softland
ev("e-cells", "s-two-writers", "runs/two-writers/RESULT.md",
   "In six cases of two writers on one file, each run once, every cell came out as the guess had it.",
   "g10", sup=["g10"], note="Could not fail: it follows from the store's model page.")
ev("e-careless", "s-two-writers", "runs/two-writers/RESULT.md",
   "In one shared lane that already held the place, a write that named nothing it replaced became current: sent last, both were taken and it covered the careful writer's text; sent first, the careful writer was the one refused.",
   "t5.3", sup=["t5.3"])
ev("e-order", "s-two-writers", "runs/two-writers/RESULT.md",
   "When both writers added at the end of the file in one shared lane, both were taken and no fact decided the order of the two parts.",
   "t6.2", sup=["t6.2", "t2.5"])
ev("e-gitparts", "s-two-writers", "runs/two-writers/RESULT.md",
   "Git with a file for each part, and the order in the files' names, stopped where both writers changed the same function and merged where both added at the end.",
   "g17", sup=["g17"], note="Could not fail.")
ev("e-merges", "s-changes", "runs/change-rate/RESULT.md",
   "Of this repository's 9 merges, one side changed no Clojure in 6; of the other three, the two sides changed no file in common in two, and 9 files in common in one.",
   "g18", opp=["g18"], note="So different files in 2 of 3 merges: under the guess's line (at least 70%), and three merges are no rate.")
ev("e-merge", "s-changes", "runs/change-rate/RESULT.md",
   "In the one merge where both sides changed files in common (9 files), both changed the same part in 7; made again with git, it stopped in 2 of the 7 and merged 5 with no word.",
   "t5.4", sup=["t5.4"])
ev("e-turns", "s-loop", "runs/pass-d/RESULT.md",
   "With the machine's load at 26, three turns took 18.2, 14.3 and 18.9 s.",
   "g4", opp=["g4"], note="The guess was under 15 s.")
ev("e-quiet", "s-quiet", "runs/pass-d/RESULT.md",
   "On a quiet machine a turn took 4.9 to 5.4 s.",
   "g22", sup=["g4"], opp=["g22"],
   note="Faster than guess 22 had it (6 to 10 s), and under guess 4's 15 s.")
ev("e-quiet-share", "s-quiet", "runs/pass-d/RESULT.md",
   "The proof and its JVM were 44 to 49% of that turn.",
   "g22", opp=["g22", "g4"],
   note="Guess 22 had 55 to 75%, guess 4 over 80%.")
ev("e-tree-out", "s-quiet", "runs/pass-d/RESULT.md",
   "Bringing the whole tree out of the store took 2.5 to 2.9 s: 16 reads, 28,239 places.",
   "g22", sup=["g22"])
ev("e-file-out", "s-quiet", "runs/pass-d/RESULT.md",
   "Bringing one file out took 0.6 to 0.9 s: 81 reads, one for each part.",
   "g22", sup=["g22"])
ev("e-act", "s-quiet", "runs/pass-d/RESULT.md",
   "The act itself took 22 to 24 ms.",
   "g22", sup=["g22"])
ev("e-sees", "s-quiet", "runs/pass-d/RESULT.md",
   "The proof that can see the change took 5.7 to 7.6 s in a JVM of its own.",
   "g22", opp=["g22"], note="Faster than the guess (15 to 40 s).")
ev("e-up", "s-quiet", "runs/pass-d/RESULT.md",
   "In a JVM that stays up, with all loaded again, the proof took 3.9 s.",
   "g22", sup=["g22"])
ev("e-ns", "s-quiet", "runs/pass-d/RESULT.md",
   "In a JVM that stays up, loading the changed namespace again took 0.04 s and the proof's checks 2.7 s, and they saw the change.",
   "g22", sup=["h3"], opp=["g22"], note="Guess 22 was under 2 s.")
ev("e-four-proofs", "s-quiet", "runs/pass-d/RESULT.md",
   "Each alone on the quiet machine, the read path's pure proof took 272.7 s and the store's other three pure proofs 5.7 s, 2.2 s and 1.6 s.",
   "t5.1", sup=["t5.1"], opp=["h3"])
ev("e-three-tests", "s-proof-tests", "runs/pass-d/slow-proof-times.txt",
   "Three of the read path's proof's 22 tests took 246 of its 258 s.",
   "g24", sup=["g24", "t5.1"])
ev("e-loads", "s-reach", "runs/relations/reach.txt",
   "The read path's proof loaded 13 of the 48 source files of the kept trees, all of them the store's.",
   "g25", sup=["t5.1"], opp=["g25"], note="Fewer than guess 25 had it (40 to 60%).")
ev("e-reach", "s-reach", "runs/relations/reach.txt",
   "47 of the 96 commits changed code in a file that the proof loads.",
   "g25", sup=["t5.1"], opp=["g25"], note="Just under guess 25 (50 to 70%).")
ev("e-task1", "s-reach", "runs/relations/reach.txt",
   "The trial's first task changed source files that the proof loads.",
   "g25", sup=["g25"])
ev("e-task2", "s-reach", "runs/relations/reach.txt",
   "The trial's second task changed no source file that the proof loads.",
   "g25", sup=["g25"])
ev("e-task3", "s-reach", "runs/relations/reach.txt",
   "The trial's third task changed no source file that the proof loads.",
   "g25", opp=["g25"], note="The guess had the third task change one.")
ev("e-oct", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "As it stood on 12 October the proof took 9 s, and its largest test 6.6 s.",
   "g28", sup=["g28", "t5.1"])
ev("e-21nov", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "As it stood on 21 November it took 12 s.",
   "g28", sup=["g28"])
ev("e-22nov", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "As it stood on 22 November it took 31 s.",
   "g28", opp=["g28"], note="The guess was at least 60 s.")
ev("e-subject", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "At the subject commit it took 252 s in that run.",
   "g28", sup=["g28"], note="At least double the 31 s, as guessed.")
ev("e-27nov", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "At a commit of the evening of 27 November it took 87 s.",
   "g28", sup=["g28", "t5.1"])
ev("e-28nov", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "At a commit of the night that followed it took 317 s.",
   "g28", sup=["g28", "t5.1"])
ev("e-only", "s-audit", "runs/audit-2/REPLY.md",
   "Of the 24 commits from the first of those two to the second, the second is the only one that changes the proof.",
   "t5.1", sup=["t5.1"], note="Counted with git in the second audit.")
ev("e-step", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "The largest step was that one night; on 2 December, where the guess had put it, the proof took 314 s.",
   "g28", opp=["g28"])
ev("e-next", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "The next commit took 323 s, against 315 s later on 28 November.",
   "g28", sup=["g28"])
ev("e-noload", "s-proof-history", "runs/pass-d/history/7f75eee.does-not-load.txt",
   "At the commit between, where the rights query came into the source, the proof did not load, and no check ran.",
   "g28", opp=["g28"], note="Not held as written: the guess was that some check fails.")
ev("e-worlds", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "With the same checks, the worlds that three of its tests walk multiplied 5.2, 4.8 and 12.6 times across that night, by the proof's own count.",
   "t5.1", sup=["t5.1"])
ev("e-store-frames", "s-proof-profile", "runs/pass-d/slow-proof-profile.txt",
   "By the JVM's sampler, the innermost frame of Softland's was the store's source in 69.7% of the samples.",
   "g29", sup=["g29"])
ev("e-store-cut", "s-proof-profile", "runs/pass-d/slow-proof-profile.txt",
   "Cut by where the proof calls into the store instead, the store's source had 58.7% of the samples without the proof's own use of the store's order of keys.",
   "g29", sup=["g29"],
   note="The file gives the samples; the share is the notebook's.")
ev("e-rights", "s-proof-profile", "runs/pass-d/slow-proof-profile.txt",
   "By the innermost frame, the code that works out rights had 5% of the store's samples.",
   "g29", opp=["g29"], note="The guess was at least half.")
ev("e-rights-wide", "s-proof-profile", "runs/pass-d/slow-proof-profile.txt",
   "Counted as widely as it can be, the code that works out rights had 39% of the store's samples.",
   "g29", opp=["g29"], note="The guess was at least half.")
ev("e-top", "s-proof-profile", "runs/pass-d/slow-proof-profile.txt",
   "The frame at the top was Clojure's or Java's in 81.8% of the samples.",
   "g29", sup=["g29"])
ev("e-hash", "s-proof-profile", "runs/pass-d/slow-proof-profile.txt",
   "By the name of the frame at the top, hashing and comparing for equality took 26.4% of the samples.",
   "g29", opp=["g29"], note="The guess was under 20%.")
ev("e-seen", "s-proof-profile", "runs/pass-d/slow-proof-profile.txt",
   "The player's set of worlds seen, counted directly, took 20.9% of the samples.",
   "g29", opp=["g29"], note="It is what the guess's line on hashing was about.")
ev("e-reading", "s-proof-profile", "runs/pass-d/slow-proof-profile.txt",
   "40.5% of the samples were in one function of the store, which works out what a read wants again in each step.",
   "t5.1", sup=["t5.1"])
ev("e-pass", "s-trial", "runs/trial/check-log.tsv",
   "Both agents' trees passed the trial's whole check in all three tasks: a check for the task and the store's four pure proofs.",
   "g13", sup=["g13", "t5.2", "h1"])
ev("e-keyword", "s-trial", "runs/trial/diffs/s-t3.diff",
   "In the third task the store's agent renamed the keyword :next-stamp in one file of the proofs; its reader lies outside the trees that were in the store.",
   "t5.2", opp=["h1"],
   note="The trial's check cannot see it, and no run shows it: the reader's own run fails before any change.")
ev("e-chars", "s-trial", "runs/trial/measure-s.json",
   "The tools gave the store's agent 133,230 characters on the first task against the file agent's 123,218, and fewer on the other two: 34,096 against 48,216, and 8,646 against 14,320.",
   "g13", sup=["g13"])
ev("e-unequal", "s-trial", "LOG.md",
   "The two runs were not equal: the session's wrapper for the checks did not parse until 20:40, the runtime was killed for lack of memory at 20:32, and one lock for the whole check made each agent wait behind the other's.",
   "g13", note="So on time the run gives no answer.")
ev("e-judge", "s-judge", "runs/trial/judge-run.txt",
   "On a tree with nothing changed the judge's probe failed, and 240 of its 240 histories broke at their first steps.",
   "g26", opp=["g26"], note="The guess had it pass there. The other two trees were not run through.")
ev("e-unrun", "s-judge", "runs/trial/unrun-proofs.txt",
   "The three proofs that the trial's check does not run passed on the untouched tree and on each agent's, in all nine runs: 51 checks in the command line's pure proof, 292 in the door's and 511 in the module's, and none failed.",
   "g27", sup=["g27", "t5.2"])
ev("e-module", "s-judge", "runs/trial/unrun-proofs.txt",
   "The module's proof took 86 to 93 s.",
   "g27", opp=["g27"], note="Faster than the guess (two to six minutes).")
ev("e-live", "s-loop", "runs/pass-d/RESULT.md",
   "With a read kept live, two changes arrived at a watch on one place after 250 and 260 ms, and at a watch on the whole lane after 230 and 260 ms.",
   "h3", sup=["h3"])

# --- line 6: what generalises
ev("e-o-share", "s-other", "runs/other-repos/RESULT.md",
   "In six other Clojure repositories, values and tables were 15.5%, 7.0%, 5.6%, 5.5%, 4.4% and 1.8% of the definitions.",
   "g16", note="Inside the guess's 5 to 15% in three of six.")
ev("e-o-tables", "s-other", "runs/other-repos/RESULT.md",
   "Part for part, in the four other repositories with ten tables or more, tables were changed 3.2, 1.2 and 1.2 times as often as computation, and in one no table changed.",
   "g16", sup=["t6.4"], note="Inside guess 16's one to two times in two of four.")
ev("e-o-prose", "s-other", "runs/other-repos/RESULT.md",
   "In the six other repositories the share of the changes to computation that touched only the docstring was 14.7%, 13.6%, 2.9%, 2.8%, 1.7% and 0.7%.",
   "g16", sup=["g16", "t6.3"],
   note="Guess 16 was under 15%. ring's 14.7% is 2.9% without the version text of its project files, which the rule reads as a docstring.")
ev("e-o-size", "s-age-size", "runs/change-rate/by-size.txt",
   "Held against functions of the tables' size, on the parts at each head, a table was changed 1.7 to 1.8 times as often in penpot, 1.4 times in sci and 0.6 times in clj-kondo, and in next-jdbc no table changed.",
   "t6.4", sup=["t6.4"])
ev("e-format", "s-format", "LOG.md",
   "By the session's own sorting of the import program's files, 77.6% of its lines that are not blank know no format of the subject.",
   "g7", sup=["g7"], note="A rough count: a file is sorted whole.")
ev("e-doc57", "s-changes", "runs/change-rate/RESULT.md",
   "57% of the changed parts changed in the docstring alone.",
   "t6.3", sup=["t6.3"])
ev("e-doc35", "s-sort", "runs/pass-e/RESULT.md",
   "Docstrings were 35% of the kept source's bytes.",
   "t6.3", sup=["t6.3"])
ev("e-old-trees", "s-proof-history", "runs/pass-d/slow-proof-history.txt",
   "To learn when the proof became slow, old trees were made again and the proof run in each; the proof had printed its count of worlds at every run, and nothing had kept a run's word.",
   "t6.5", sup=["t6.5"])

# ------------------------------------------------------------ the two forms
# The page rounds, sums and divides; a result file keeps what its run printed.
# Where the two state one number in two forms, the pair is written here and
# `build.py` holds it: the file has each of its numbers, and they give the
# sentence's number at the sentence's precision.
#   evidence id -> {the sentence's number: the file's own form}
#   evidence id -> {the sentence's number: ([the file's numbers], how they give it)}


def _mb(a):
    return a / 1e6


def _sum(*a):
    return sum(a)


def _ratio(a, b):
    return a / b


def _gap_ms(a, b):
    return (a - b) * 1000


def _turn(ms, tree, proof):
    return ms / 1000 + tree + proof


FORMS = {
    "e-share": {"37.5": (["0.375"], lambda a: a * 100)},
    "e-diff": {"1.6": (["1,614,365"], _mb)},
    "e-files": {"13.2": (["13,183,784"], _mb), "8.2": "8.17"},
    "e-parts": {"5.7": (["5,717,843"], _mb), "3.5": "3.54"},
    "e-apart": {"4.9": (["4,910,109"], _mb), "5.7": (["5,717,843"], _mb),
                "86": (["4,910,109", "5,717,843"], lambda a, b: a / b * 100)},
    "e-83": {"105": (["65", "19", "21"], _sum),
             "83": (["31588912", "40863524", "10275261"], lambda *a: sum(a) / 1e6),
             "252": (["193298", "23050", "35523"], lambda *a: sum(a) / 1e3)},
    "e-gaps": {"2,458": (["1226", "1232"], _sum)},
    "e-older": {"31": "31.0", "20": "19.8"},
    "e-lived": {"2.2": "2.21"},
    "e-bybyte": {"1.1": "1.09"},
    "e-past30": {"2.4": "2.44"},
    "e-first": {"1.8": "1.77"},
    "e-plain": {"78": (["73", "5"], _sum)},
    "e-54": {"54": (["38", "16"], _sum)},
    "e-turns": {"18.2": (["93", "9.97", "8.1"], _turn),
                "14.3": (["55", "7.11", "7.1"], _turn),
                "18.9": (["47", "5.20", "13.7"], _turn)},
    "e-tree-out": {"2.5": "2.46", "2.9": "2.89"},
    "e-file-out": {"0.6": "0.62", "0.9": "0.90"},
    "e-up": {"3.9": "3.87"},
    "e-live": {"250": (["3.25", "3.0"], _gap_ms), "260": (["8.26", "8.0"], _gap_ms),
               "230": (["3.23", "3.0"], _gap_ms)},
    "e-three-tests": {"246": (["64.1", "122.7", "59.5"], _sum), "258": "258.312412358"},
    "e-worlds": {"5.2": (["448,200", "86,601"], _ratio), "4.8": (["188,719", "39,172"], _ratio),
                 "12.6": (["225,135", "17,905"], _ratio)},
    "e-store-cut": {"58.7": (["11,774", "1,870", "16,883"], lambda store, straight, n: (store - straight) / n * 100)},
    "e-rights": {"5": "5.2"},
    "e-rights-wide": {"39": "38.9"},
    "e-size": {"1.8": "1.81", "1.5": "1.47"},
    "e-two-tables": {"36": (["18", "18"], _sum)},
    "e-doc57": {"57": "57.3"},
    "e-doc35": {"35": "35.4"},
    "e-fields": {"6": (["5", "1"], _sum)},
    "e-ns": {"2.7": "2.65"},
    "e-o-size": {"1.7": "1.67", "1.8": "1.80", "1.4": "1.43", "0.6": "0.63"},
}

# The lines of the file that hold an observation's numbers, where the numbers
# stand in more than one of its tables and a search would find them elsewhere
# too. `build.py` holds each line against the numbers.
AT = {
    "e-rung1": [616],
    "e-rung2": [617],
    "e-rung3": [618],
    "e-rater": [473, 476, 477],
    "e-fields": [9, 10, 15],
    "e-made": [229, 230, 231],
    "e-merges": [594, 598, 601],
    "e-merge": [654, 655, 656],
    "e-ns": [260, 261],
    "e-21nov": [14],
    "e-unrun": [20, 23, 26],
    "e-83": [15, 17, 21, 35, 37, 41, 54, 56, 60],
    "e-two-tables": [90, 166, 167],
    "e-worlds": [37, 38, 52, 53, 67, 68],
    "e-store-cut": [15, 205, 213],
}

# ----------------------------------------------------------------- requests
# (id, title, what is asked, the claims it would test, the planned study)

REQUESTS = [
    ("r1", "Test whether an agent with the store alone does as well as one with files",
     "The first of three sentences drafted for a next sheet. It still lacks two lines that only Sid can write: what he would do differently if it turned out false, and who checks.",
     ["h1"], ["s-planned-agents"]),
    ("r2", "Ask Sid which things he would call understood, and would want to change as records",
     "The fourth line of the sheet turns on his list and not on a run. The second drafted sentence can be tested against it.",
     ["h2"], ["s-planned-understood"]),
    ("r3", "Build what would check one changed definition in seconds, and time it",
     "A target for something not built: a process that stays up, holds the code, takes a changed part from a watch, loads it and runs the proofs that load that part's file. Its pieces were each measured once; what joins them was not built. False today for the 13 files that the read path's proof loads: a process that stays up does not change that, the proof does.",
     ["h3"], []),
    ("r4", "Keep a grouping that is not a file as a stored thing",
     "The parts that use one function, or the parts that one change touched. A view of the session for a later sheet.",
     ["t1.2"], []),
    ("r5", "A first thing that is not code, with two writers",
     "An outline would meet the question of order on its first day. A view of the session for a later sheet.",
     ["t6.2"], []),
    ("r6", "Count where changes go, and what they are made of, across more repositories",
     "From git alone, days. Four repositories with a rate, few tables in three of them and one against, do not carry the sentence. Worth a week only if a reading of the field that mines repositories finds the count by class of definition missing.",
     ["t4.1", "t6.4"], []),
    ("r7", "Have someone who did not build it try to break the third form of the report",
     "Five things in it the examiner never saw: the turn's times on a quiet machine, the slow proof timed test by test, which commits can reach that proof, and the change count held against age and against size. Five more nobody but the session has seen: a check of the numbers against their files, the proofs that the trial's check leaves out, the judge's own run, the slow proof at ten earlier commits, and a sampler's count of where its time goes.",
     ["t5.1", "t4.1"], []),
]

# ----------------------------------------------------------------- documents

DOCS = [
    ("doc-report", "REPORT.md", "Softland code in Softland: the report",
     "The long form, in its third form. An examiner read the first two."),
    ("doc-notebook", "LOG.md", "The notebook of the night",
     "Each guess at its time, each result, each slip and what was done about it."),
]

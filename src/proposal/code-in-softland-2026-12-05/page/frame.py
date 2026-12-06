"""The page's frame: the experiment as a lab would give account of it.

`content.py` holds the evidence: every figure, typed from a run's RESULT
file, and the passages that were checked against those files. This file
arranges them. Each line of Sid's sheet is one question, and each question
has the same steps: what was run, what was expected before the run and what
came back, the evidence, what to take from it, what it does not show, and
what comes next.

Written on 6 December, after Sid read the page's third form and said that it
answered what was done (LOG.md, "The page as an experiment's account"). No
number is typed here that `content.py` or REPORT.md does not hold; the one
new table (three rules for what makes a part the same thing) is the report's
own, from runs/pass-c/RESULT.md. The frame's own sentences are the
session's, and nobody else has read them.
"""
import content

R = "runs/"

SHEET = [
    "Curious what it would look like",
    "Get understanding on how storing in different way than files can work out",
    "How much can file → DB extraction can work?",
    "Having clarity on how smth I understand can be CRUD vs having pure code in data",
    "How do I optimise for building in softland",
    "There is generalisation to be derived from this work vs future work",
]


def data():
    old = content.data()
    blocks = {b["title"]: b for b in old["blocks"]}
    used = set()

    def block(title):
        used.add(title)
        return blocks[title]

    def figs(title, leave=()):
        b = block(title)
        have = [f["title"] for f in b["figures"]]
        for t in leave:
            assert t in have, (title, t)
        return [f for f in b["figures"] if f["title"] not in leave]

    def fig(title, figure):
        got = [f for f in block(title)["figures"] if f["title"] == figure]
        assert len(got) == 1, (title, figure)
        return got[0]

    # the guesses, by number
    gblock = block("The session's guesses, each written before its run")
    grows = gblock["figures"][0]["rows"]
    guess = {r[0]: {"n": r[0], "g": r[1], "ran": r[2], "kind": r[3]["chip"], "t": r[3]["t"], "note": r[3].get("note")}
             for r in grows}
    assert sorted(guess) == list(range(1, 30)), sorted(guess)
    placed = []

    def expected(*ns):
        placed.extend(ns)
        return [guess[n] for n in ns]

    # the findings of the third form, by their first words
    finds = old["findings"]

    def finding(start):
        got = [f for f in finds if f["t"].startswith(start)]
        assert len(got) == 1, start
        used.add("finding: " + got[0]["t"])
        return got[0]

    # the sheet's lines as content.py holds them must be the lines used here
    for b in old["blocks"]:
        assert b["sheet"] is None or b["sheet"] in SHEET, b["sheet"]
    assert old["sheet"]["look"] == SHEET[0]

    B1 = block("In, and back out")
    B2 = block("How far extraction goes")
    B3 = block("What is data by its form, and what is done to it")
    B4 = block("Two writers on one file")
    B5 = block("The loop: a change, the tree out, a proof")
    B6 = block("The trial: one agent with the store alone, one with files")
    B7 = block("What is Softland's own, and what is shared")

    GRAIN = "What 90 commits write into an append-only store, by grain"
    ANSWER = "An answer to the sheet's line, as far as the night reaches"

    identity = {
        "type": "table", "wide": True,
        "title": "97 commits replayed as acts, under three rules for what makes a part the same thing",
        "sub": "The commits that touch the store and its proofs. Under each rule the tree at four commits equals git's.",
        "head": [{"t": ""}, {"t": "the id is made from the name", "num": True},
                 {"t": "an id of its own, kept by a matcher", "num": True}, {"t": "the id is the content", "num": True}],
        "rows": [
            ["facts for 97 commits", "47,748", "67,835", "25,386"],
            ["facts for the median commit", 99, 148, 72],
            ["acts", 256, 331, 179],
            ["a commit that moves 13 files", "3,689 facts, 15 acts", "199 facts, 1 act", "173 facts, 1 act"],
            ["a word renamed through the tree", "371 facts", "780 facts", "502 facts"],
            ["a past tree", "by reading every act of the lane", "the same", "by reads alone"],
        ],
        "src": R + "pass-c/RESULT.md",
        "after": "The id of its own wrote the most. The session's reading of why is a fault in its own matcher: it matched the blank gaps between forms by equal text, 29,816 times, and a gap of two newlines is the same text as a hundred others, so parts were numbered again all around them (25,930 of its 36,452 replacing facts are order numbers). The matcher was not mended and run again, so no run shows this rule cheap. The id as content needed 67,858 reads before its 25,386 facts, since the store has no write that holds only if the place is empty.",
    }

    experiments = []

    # ---------- 1 · what it would look like ----------
    experiments.append({
        "answer": "A file becomes a thing, and each top-level form in it a thing of its own, with its kind, its name, its order and its text as facts. One file of the store's own source can be opened below. Every shape stored that night was still a file in pieces: no other grouping was tried.",
        "firm": "Shown. Each fact in the view is as a read gave it back.",
        "parts": [{
            "did": old["oneFile"]["prose"],
            "expectedNote": "No guess was written for this line: it asks for a look.",
            "oneFile": True,
        }],
        "take": [
            {"t": "Code in the store is things with facts, and a part's text is one fact among them.",
             "d": "The file is a thing with its path. Each top-level form, and each gap between forms, is a thing with its kind, its order number, its text and a fact that points at the file; a form has its name as well. The store holds the text and knows a part's kind and name. What the code means it does not know.",
             "how": "Shown for one file of 1,511 bytes. The same program cut every text file of the repository."},
            {"t": "Every stored shape was a file in pieces.",
             "d": "Each part hangs on its file, the file's order is the only order, and every read made files again. Sid's line of June asks for more: “situating and grouping functions in different ways”. No run kept a grouping other than the file as a stored thing. The nearest was the trial, whose agent never saw a file: it read and changed parts that a search or a name had found, across files.",
             "how": "Read from what was run. The examiner's point, and it stands."},
        ],
        "notShown": [
            "What code looks like when it is grouped by anything but its file.",
            "What it is like for a person to work on. Only agents did.",
        ],
        "next": {"items": [
            "A grouping that is not a file, kept as a stored thing: the parts that use one function, or the parts that one change touched. A view of the session for a later sheet.",
        ]},
    })

    # ---------- 2 · storing in a different way than files ----------
    experiments.append({
        "answer": "For text it works: every text file went in as parts and came back with git's id, and the store's own source, brought out of the store as a tree, passed five of the store's proofs with the same counts as a clean checkout. That could hardly have failed. The seven jobs that a file does at once come apart in the store, each into a thing of its own. What did not come over: bytes, which are half of the repository's; a file's mode; an order that two writers can share; the past as a read; and a change of more than 256 facts taken whole.",
        "firm": "Ran, and the headline could hardly have failed: a cut that tiles a text gives the text back. The costs were open, and two of the guesses about them failed.",
        "parts": [{
            "did": [B1["prose"][0],
                    "Then a runtime was started from the tree that came out of the store, and the code was sent into that one too. And the history's commits were counted by what each would write into a store that only appends: whole files, parts, or git's own diff."],
            "expected": expected(1, 9, 14, 15),
            "lead": B1["prose"][1:],
            "figures": figs("In, and back out") + [fig("Two writers on one file", GRAIN)],
        }],
        "take": [
            finding("The code sits in the store as text"),
            {"t": "A file does seven jobs at once, and in the store they come apart.",
             "d": "A name, an order, a unit of loading, of saving and of conflict, of permission, of reading, and of history. In the store each is a thing of its own (the third table above). Which of them must stay together is the language's to say: in Clojure the namespace stays a real thing.",
             "how": "A view of the session, not a run."},
            {"t": "The store gave three things that files do not.",
             "d": "A change is one fact: the limit max-facts went from 256 to 300 in one act, answered in 282 ms. Who uses a thing is a read: the four users of next-stamp in 16 reads and 0.31 s. And two lanes over one base are two versions of the code at once, with no copy of what they share.",
             "how": "Ran, once each."},
            {"t": "By parts, history costs three and a half times git's diff.",
             "d": "At the median a commit's changed parts are 37.5% of its changed files' bytes: changes land in large parts, such as a namespace's docstring. Each changed part written again whole is 5.7 MB over 90 commits, against 1.6 MB of added lines in git's patches. With the docstring as a fact of its own it is 4.9 MB, 86% of that, where the guess was 55 to 75%.",
             "how": "Ran, from git alone. Both guesses failed."},
            finding("The store lacks fifteen things"),
        ],
        "notShown": [
            "Anything that is not text. 317 files, half of the repository's bytes, stayed outside.",
            "Speed on a real cluster. Every time is from an in-process cluster on a four-core machine.",
            "Whether the key names and shapes are right. They were made in an hour to get the runs going.",
            "A store that is kept. That night's store ended with its container, and the acts are kept as files.",
        ],
        "next": {"items": [
            "Of what the store does not have (below): a value that is bytes, a read as of a stamp, a change of more than 256 facts taken whole, and a file's mode. Lines 1, 6, 7 and 15.",
            "Whether a run of this study is kept in Sid's depot stands in an order with the gate rules that the study asks for. The order is his (below, under whose to decide).",
        ]},
    })

    # ---------- 3 · how much can extraction work ----------
    experiments.append({
        "answer": "All the way for text and parts, which ask nothing about meaning. As far as the tool reaches for names and uses: a parser cut 809 of 814 files, and clj-kondo's uses were wrong for 7 functions. Above that it is design work, case by case: three definitions were made from facts. Code that the medium itself runs was not tried. The hard part of extraction is what makes a part the same thing tomorrow: three rules ran, and the session guessed their costs wrong.",
        "firm": "Ran, in one repository. The scale of steps is a view.",
        "parts": [{
            "did": ["The files were cut by a parser into named parts, and the uses that clj-kondo finds were written in as things. Then the 97 commits that touch the store and its proofs were replayed as acts three times, each time with another rule for what makes a part the same thing after a change: an id made from its name, an id of its own that a matcher keeps, and its content as the id. Three definitions were also made from facts; those are under the next line of the sheet."],
            "expected": expected(2, 6, 3, 8, 20),
            "lead": B2["prose"],
            "figures": [fig("How far extraction goes", "The steps, and how far each went tonight"), identity,
                        fig("How far extraction goes", "The kept source, by bytes: 836,406 in 48 files")],
        }],
        "take": [
            {"t": "Extraction is complete where it asks nothing about meaning, as good as the tool where a tool knows the language, and design work above that.",
             "d": "Text and parts: every text file. Named parts: 809 of 814 Clojure and EDN files. Uses: 70,109 from clj-kondo, with a hole that ran. For 7 functions written with a declare the uses joined the declare, so the store's answer to which definitions nothing uses was 20 where the tool's own file says 13. A declared model: three cases, each with a maker written for it.",
             "how": "Ran, in one repository."},
            {"t": "The hard question is what makes a part the same thing tomorrow, and no rule for it is free.",
             "d": "By its name, a commit that moves 13 files is 3,689 facts. With an id of its own, a matcher has to guess which part is which, and the session's wrote the most. With its content as the id, a function is a value and never a place, so none of the store's means that work on places apply to it.",
             "how": "Ran: three replays of the same 97 commits. The session guessed a median of 30 facts or fewer, and the id of its own as the cheapest. Both wrong."},
            {"t": "A blank between two things is no thing.",
             "d": "The cut gave every gap between forms a thing and an id, since the parts had to tile the file: 1,232 of the 2,458 parts of the kept source are gaps. Matching them by their text is what made one rule cost the most. Not every gap is blank: those that hold a header in a comment were judged as things.",
             "how": "Counted, and judged by a reader who saw the matcher's rows and not its reasons."},
            {"t": "Which identity is native depends on where the truth lives.",
             "d": "While git is the truth, the name: it is the only rule that survives a trip through files with nothing kept on the side, and a rename is a death and a birth. When the store is the truth, the thing's own id, with name and content as facts on it: the writer says which thing it writes to, and no matcher has to guess. That ran once, in the trial, where a renamed function kept its id.",
             "how": "A view of the session, held against Sid's question of June: which is native, and which derived."},
        ],
        "notShown": [
            "Code that the medium itself runs. Not tried.",
            "A matcher that leaves the gaps alone. The fault was counted and not mended, so no run shows an id of its own to be cheap.",
            "Any language but Clojure and EDN. Markdown was cut by sections and other text by runs of lines, which are parts with no meaning.",
        ],
        "next": {"items": [
            "What makes a piece of code the same thing tomorrow is theirs to choose: whoever writes code into a lane. The session's default for Softland's own lanes is below, under whose to decide.",
            "A cut for keeps gives a blank gap no thing, and says where a header belongs.",
        ]},
    })

    # ---------- 4 · CRUD against pure code in data ----------
    experiments.append({
        "answer": "This is the line that the night answered least. By its form a tenth of the definitions is data, and it takes a tenth of the changes. In the tables, what changes in a row is code 54 times in 64, so a table is not CRUD as it stands. Three things were made from facts and gave their code back, and in one of them a single plain fact changed who may write a setting. So whether a thing can be CRUD turns on whether whoever changes a row can foresee what the change does. No count of forms shows that, and nobody asked Sid which things he understands.",
        "firm": "Counted, in one repository, by a rule of form. The conclusion is a view.",
        "parts": [{
            "did": [B3["prose"][0],
                    "Then the changes of 96 commits were counted by class and by what changed, and three definitions were taken apart into facts, each with a maker that writes the code back."],
            "expected": expected(5, 19, 11, 12, 23, 21),
            "lead": B3["prose"][1:],
            "figures": figs("What is data by its form, and what is done to it"),
            "grid": True,
        }],
        "take": [
            finding("A table that holds code is changed"),
            finding("In the tables, what changes in a row is code"),
            {"t": "Held as facts, a change is one fact with a meaning, and it costs a maker.",
             "d": "Three cases ran: the six limits, the store's keys, and the command line's commands. The made text was the same bytes in two and the same forms in the third. A change was one fact, one fact, and seven. What stayed code in the maker: the form of a definition, the order and padding inside a map, and every piece of code inside a table.",
             "how": "Ran, three cases that the session chose."},
            {"t": "Plain rows are not enough.",
             "d": "In the second case one plain fact of the store's keys changed who may write a setting, and 2 of 754 checks failed. Such a fact is not a description. It needs the care that code gets.",
             "how": "Ran once. What it means is a view."},
        ],
        "takeProse": B3["closing"],
        "notShown": [
            "Which things Sid understands, and whether he would want to change them through anything but the code. Nobody asked him.",
            "What those who use Softland may want to choose in the tools around the store. The trees that were looked at are the floor, by the session's choice.",
            "A change in the form of a plain value's fields. The count sees one only when the set of key names over all rows changes.",
            "Any repository but this one, for the count of rows: 140 changes, 121 of them to twenty definitions.",
        ],
        "next": {"items": [
            "The first question of the next sheet, to Sid: which things would you call understood, and want to change as records? The second of the drafted sentences below can be tested against that list.",
            "One default of one tool, kept as facts and read at run: how the command line reads a bare word. The session's position, below under whose to decide (line 4).",
        ]},
    })

    # ---------- 5 · optimise for building ----------
    trial_figs = figs("The trial: one agent with the store alone, one with files", leave=(ANSWER,))
    answer_list = fig("The trial: one agent with the store alone, one with files", ANSWER)
    experiments.append({
        "answer": "First the check, which needs no store: one proof is four and a half minutes of every whole check, and half of the commits change no code in a file that it loads. Then what the store adds to a turn: 2.5 to 2.9 s to bring the tree out. Then the reads that code asks for and the store lacks, a find by text first. Then two writers: in a shared lane that already holds the place the careless writer wins, and no design exists yet. An agent with the store alone got the same three small changes past the check as one with files, and on speed that run says nothing. Until those reads and that design exist, git stays the place of truth.",
        "firm": "One run of each agent and of each two-writer case, and times from one machine. The order of the answer is a view.",
        "parts": [
            {"title": B4["title"],
             "did": B4["prose"][:1],
             "expected": expected(10, 17, 18),
             "lead": B4["prose"][1:],
             "figures": figs("Two writers on one file", leave=(GRAIN,))},
            {"title": B5["title"],
             "did": B5["prose"][:1],
             "expected": expected(4, 22, 24, 25, 28, 29),
             "lead": B5["prose"][1:],
             "figures": figs("The loop: a change, the tree out, a proof"),
             "grid": True},
            {"title": B6["title"],
             "did": B6["prose"][:1],
             "expected": expected(13, 26, 27),
             "lead": B6["prose"][1:],
             "figures": trial_figs},
        ],
        "take": [
            finding("One proof is nearly all of the whole check"),
            finding("An agent with the store alone"),
            finding("In a lane that two writers share"),
            finding("A part is finer than a file"),
        ],
        "notShown": [
            "Whether working this way is better, for Sid or for agents. One agent did three small tasks in it, once, under conditions that were not equal.",
            "How often each two-writer case happens in real work, and whether what git merged with no word in the one real merge was wrong.",
            "What the slow proof takes on Sid's machine. Every second of it here is this container's. The ratios between commits do not depend on the machine.",
            "Whether that proof has to walk every order at its present size. The session read its player and did not judge it.",
            "What the store's reading costs a live read in the product. The sampler's two fifths are of a proof whose worlds hold a handful of rows.",
            "Whether an agent that learned on files does well in a store whose tools were made over years and not in an hour.",
            "Whether the store agent's renamed keyword breaks the judge. The judge's own run fails before any change, so no run shows it.",
        ],
        "next": {"title": "In the order of what each would save", "sub": answer_list["sub"],
                 "items": answer_list["items"], "ordered": True},
    })

    # ---------- 6 · generalisation ----------
    experiments.append({
        "answer": "Any import of anything answers six questions: the cut, identity over time, order, references, the way back out, and where the truth lives while both forms exist. The most general thing found is about order: nothing lets a writer say “only if this place is still as I saw it” about a place that it does not hold yet, so the first two people who write in one outline will meet what the two writers met. Of the counts, the prose is Softland's own: 55% of the changes to a function touch only its docstring, against under 15% in six other repositories.",
        "firm": "A view. Nothing that is not code was run. The counts over six other repositories are a first count, with no row checked by hand.",
        "parts": [{
            "did": [B7["prose"][0],
                    "The rest of this section is a view. Nothing that is not code was run, beyond markdown going in by its sections and coming back."],
            "expected": expected(16, 7),
            "lead": B7["prose"][1:],
            "figures": figs("What is Softland's own, and what is shared"),
            "grid": True,
        }],
        "take": [
            {"t": "Any import answers six questions, and code is the easy subject for two of them.",
             "d": "The cut, identity over time, order, references, the way back out, and where the truth lives while both forms exist. For code a parser gives the cut exactly and a build checks the way back out. Order has meaning in Clojure, and it failed its first two-writer case.",
             "how": "A view of the session."},
            {"t": "The most general thing found is about order.",
             "d": "Every list, outline and document has an order. The store has no rule for two parts with one order number, and nothing lets a writer say “only if this place is still as I saw it” about a place that it does not hold yet. The first two people who write in one outline will meet what the two writers met.",
             "how": "A view, from one two-writer case that ran."},
            finding("Half of the changes to a function here"),
            {"t": "Whether a table is changed more often than a function of its size is no general sentence either way.",
             "d": "Of the five repositories with ten tables or more, Softland among them: more often in three (1.4 to 1.8 times), less often in one, never in one.",
             "how": "A first count: few tables in three of them, windows from seven weeks to two years, and no row checked by hand."},
            {"t": "What a check found and what it cost are facts about the act that it checked.",
             "d": "To learn when one proof became slow, the session made ten old trees again and ran the proof in each. The proof had printed its count of worlds at every run since October, and nothing kept a run's word. If whoever runs a proof writes its counts and its time into the lane beside the act that it checked, “which act made this check slow” is a read.",
             "how": "A view, not built. Whether to keep such facts, and in which lane, is the choice of whoever runs the proofs."},
        ],
        "notShown": [
            "Anything about what is not code. Nothing but code and markdown went in.",
            "A rate for other repositories: four have a rate at all, and the rule reads form and not meaning (it sees a little over half of sci's code).",
        ],
        "next": {"items": [
            "A first thing that is not code, with two writers. An outline would meet the question of order on its first day. A view of the session for a later sheet.",
        ]},
    })

    assert len(experiments) == len(SHEET)
    for i, e in enumerate(experiments):
        e["n"], e["id"], e["q"] = i + 1, "q%d" % (i + 1), SHEET[i]
    assert sorted(placed) == list(range(1, 30)), sorted(placed)
    assert len([u for u in used if u.startswith("finding: ")]) == len(finds), "a finding of the third form is not placed"

    # ---------- the sections after the six questions ----------
    def after(title, new_title, id_):
        b = dict(block(title))
        b["title"], b["id"] = new_title, id_
        return b

    kinds = [("held-yes", "held"), ("held-partly", "held in part"), ("held-no", "not held"), ("held-construction", "could not have failed")]
    count = {k: sum(1 for g in guess.values() if g["kind"] == k) for k, _ in kinds}
    assert sum(count.values()) == len(guess)
    trust = {
        "sheet": None, "id": "trust", "title": "How far to trust this",
        "prose": [
            "One repository, one machine, one night, and one run of each thing unless a figure says otherwise. So nothing on this page is a rate, and nothing here says that one way of working is better than another.",
            old["provenance"],
            "On 6 December the page was arranged again, as an experiment's account: Sid had read the third form and said that it “felt more about answering the what was done”. No number changed, and one table came over from the report (three rules for what makes a part the same thing). The frame's own sentences (the answer to each line, what each section takes, what it does not show, what comes next) were written then, from the report, and nobody but the session has read them.",
        ] + gblock["prose"],
        "figures": [
            {"type": "bars", "title": "The %d guesses, by how they came out" % len(guess),
             "sub": "Each was written before its run, and each stands in its section above with what came back.",
             "rows": [{"name": name, "value": count[k], "label": "%d of %d" % (count[k], len(guess)), "quiet": k == "held-construction"}
                      for k, name in kinds],
             "src": gblock["figures"][0]["src"],
             "after": gblock["figures"][0]["after"].replace("is not in the table", "is not among them")},
            {"type": "list", "title": "What the night cannot show, beyond what each section says",
             "items": [
                 "Whether working this way is better, for Sid or for agents. One agent did three small tasks in it, once, under conditions that were not equal.",
                 "Anything about speed on a real cluster. Every time is from an in-process cluster on a four-core machine with up to six builders beside it, but for one set of turn times, one of proof times and the slow proof's history, taken with nothing beside them.",
                 "Whether the key names and shapes are right. They were made in an hour to get the runs going.",
                 "Anything about what is not code. Nothing but code and markdown went in, and every stored shape was a file in pieces.",
             ],
             "src": "the report, “What tonight cannot show”"},
        ],
        "grid": True,
    }
    assert "is not among them" in trust["figures"][0]["after"]

    method = {
        "sheet": None, "id": "method", "title": "How it was run",
        "prose": [
            "The sheet names a task and six lines of why. The session read three different things under the task and kept them apart: the code is stored in Softland, so that files are made from it; the code is understood by Softland, so that one can ask who uses a thing; and Softland is built from inside Softland, so that a change in the medium becomes a change in the running system.",
            "The first procedure had seven passes and seven guesses. At 19:50, with the first results in, the session saw that its headline, “comes back byte for byte”, was true by construction, and added runs whose results it did not know: the id as content, two writers on one file, the second turn, a count of where changes go, and a trial of an agent that builds with the store alone. An outside view, asked for with no sight of the session's own, then showed that the two-writer run also follows from the store's model page. Its eleven weak points led to five more runs.",
            "The session planned the runs, wrote every brief and every guess, judged each result and wrote the report. Eight builders wrote and ran the programs, each from a brief that is kept, and none of them committed. One outside view, one second rater and one labeller of the matcher each saw only what their brief names. Two agents ran the trial. An examiner was asked to break the report, twice. Every act of the night went into a store that ended with the container, and the acts are kept as files.",
        ],
        "figures": [
            {"type": "list", "title": "What went wrong in the running",
             "sub": "Each is in the notebook at its time.",
             "items": [
                 "The session guessed the clock several times in place of reading it.",
                 "One builder lost a lane's id.",
                 "The kernel killed one runtime for lack of memory at 20:32, which took the trial's store and one builder's lanes with it.",
                 "The session's own wrapper for the trial's checks did not parse until 20:40.",
                 "The first draft of the report went against two entries of the store's Decisions sections, which the examiner found.",
                 "The session took three of the examiner's findings into the second draft without checking them, and each was wrong.",
                 "It guessed that the judge's run passes on the untouched tree without having read the file that says it does not.",
                 "It had the slow proof's four and a half minutes for most of an hour before it read the proofs' page, which says “a few seconds”.",
                 "Its program for the sampler's stacks read five frames of each at first, which it saw before anything was written from that count.",
                 "Twice in the last hour it asked git about part of a tree and wrote the answer as if for the whole, which the second audit found.",
                 "No result file was lost.",
             ],
             "src": "the report, “Who did what, and where everything is”"},
            {"type": "table", "title": "Where everything is",
             "sub": "Under src/proposal/code-in-softland-2026-12-05/ on the branch that was pushed.",
             "head": [{"t": "what"}, {"t": "where"}],
             "rows": [
                 ["the report: the long form, with the grounds for each line", "REPORT.md"],
                 ["the notebook, in order, with every guess before its run", "LOG.md"],
                 ["the procedure, fixed before the first act", "PROTOCOL.md"],
                 ["each run's result, named under every figure", "runs/"],
                 ["the briefs that the builders worked from", "briefs/"],
                 ["the program", "bin/x1 and src/x1/"],
                 ["the examiner's findings, first and second read", "runs/examiner/"],
                 ["the night's acts as files", "runs/log/"],
                 ["a run against Sid's depot", "RERUN.md"],
             ]},
        ],
        "grid": True,
    }

    tail = [
        after("What the store does not have for this use", "What the store does not have for this use", "lacks"),
        after("What research could come of it", "What research could come of it, and what would make it a test", "test"),
        after("What is whose to decide", "What is whose to decide", "whose"),
        trust,
        method,
    ]
    assert used >= set(blocks), set(blocks) - used

    return {
        "meta": {
            "kicker": old["meta"]["kicker"],
            "lede": [
                "Sid's sheet set one task, Softland's code in Softland, and six lines of why. This page takes each line as a question and gives, for each, what was expected before the run, what came back, what to take from it, what it does not show, and what comes next.",
                "In short: the code can live in the store as text cut into parts, and an agent made three small changes there with no file in front of it. What slows a checked change most is one proof of four and a half minutes, and work in files pays for it too. What the store lacks for code is fifteen things, each met in a run. The line that the night answered least is the one on CRUD.",
            ],
            "footer": old["meta"]["footer"],
        },
        "kind": {
            "title": "The kind of experiment",
            "prose": [
                "A lab can be set up to test a claim. It states a sentence that could turn out false, sets it against something, runs enough cases, and has someone else check. This sheet did not ask for that. It asked what a thing would look like, and for understanding.",
                "So the night was run as a first look, the way a lab works that builds its own tools. Softland's code went into Softland's store, was read and changed there, came back out and was built: once, in one repository, in one night. What broke is the list of what to build next. Engelbart's lab worked this way and called it bootstrapping (recalled by the session, not read for this page). Softland's root page names the same aim: “to make Softland itself understandable and buildable from inside the medium”.",
                "Two things kept it honest. A guess was written before each run, so that a result could surprise. And an examiner was set on the report to break it, twice. Where a guess could not have failed, the page says so.",
            ],
            "can": {"title": "A first look can show", "items": [
                "that a thing can be done, by doing it once",
                "what it cost, in this one case",
                "where it broke, and what the store answered",
                "where a guess written beforehand was wrong",
            ]},
            "cannot": {"title": "It cannot show", "items": [
                "a rate: one of anything gives none",
                "that one way of working is better than another",
                "what holds outside this repository, beyond a first count over six others",
                "what Sid understands or wants: nobody asked him",
            ]},
            "after": "The page ends in what would turn a first look into a test: six lines for the next sheet, and three sentences that a run could prove false.",
        },
        "answers": {"title": "The sheet's six lines, and the answer to each"},
        "surprises": {
            "title": "Where the guesses failed",
            "sub": "These taught the most. All 29 guesses stand in their sections, each with what came back.",
            "items": [
                {"t": "What slows a checked change.",
                 "d": "Nobody guessed it, because nobody was looking. One proof takes four and a half minutes of every whole check, and its page says “a few seconds”. It took 9 s on 12 October. The session then guessed its largest step at 2 December. The step is one night, 27 to 28 November."},
                {"t": "What a commit costs in facts.",
                 "d": "Guessed: 30 facts or fewer at the median. Ran: 99, 148 and 72, under three rules for what makes a part the same thing. The rule that was guessed cheapest wrote the most."},
                {"t": "How much of a file a change touches.",
                 "d": "Guessed: a commit's changed parts are under 15% of its changed files' bytes. Ran: 37.5%. Changes land in large parts, so a store that writes each changed part again writes 3.5 times git's diff."},
                {"t": "Whether data changes less often than code.",
                 "d": "Guessed: plain values change less often than computation. Ran: as often, 203 against 200 changes for each 100 parts. The tenth of the code that is data by its form takes a tenth of the changes."},
                {"t": "How much slower an agent is with the store alone.",
                 "d": "Guessed: at least twice the time. The run cannot say. The conditions were not equal, by the session's own faults, and the two clocks do not end at the same thing."},
                {"t": "What the repository already said.",
                 "d": "Twice in the last hours the session measured before it read. The judge's own file says that its run fails, and the proofs' page says how long the slow proof takes. Each was one search away."},
            ],
        },
        "changes": {
            "title": "What follows from it",
            "sub": "The first four are in the order of what each would save in building. The last two are for the next sheet. Each is a view of the session, for Sid to turn.",
            "items": [
                {"t": "Look at the slow proof before anything in the store.",
                 "d": "It is nearly all of every whole check, with files as with the store, and half of the commits change no code in a file that it loads. The proof is Sid's. Two small things are a session's to do and were left alone that night: the sentence on its time in the proofs' page, and a check that holds the proof's own count of worlds.",
                 "to": "q5", "toLabel": "The fifth line"},
                {"t": "Sort the fifteen things that the store does not have for this use.",
                 "d": "Seven are Sid's to decide: five rules of a gate and two kinds of value. Six are reads, which a session may build, and a find by text comes first: the trial's agent read 83 MB from the store to change a few kilobytes. Two belong to the tool that writes code in.",
                 "to": "lacks", "toLabel": "What the store does not have"},
                {"t": "Design two writers of one thing.",
                 "d": "Sid gave the direction on 27 November, and no design exists. Until then a second writer is protected only where the lane already holds the place and the writer names the fact that it read. The first step is in Softland's own tools: the command line's write names nothing that it read.",
                 "to": "whose", "toLabel": "Whose to decide"},
                {"t": "Keep git as the place of truth until those exist.",
                 "d": "Over files the store gave: who uses a thing as a read, two versions with no copy, a change pushed live, and work on parts with no file in front of the worker. It took away a find by text, an undo, a file's mode, and git's merge of two changes that lie apart inside one function."},
                {"t": "Ask Sid the question that the night could not answer.",
                 "d": "Which things he would call understood, and would want to change as records. The line on CRUD turns on it, and it is the first question of the next sheet.",
                 "to": "q4", "toLabel": "The fourth line"},
                {"t": "Write the next sheet so that it can give a verdict.",
                 "d": "Six lines from Sid before the run: a sentence that could turn out false, what he would do differently if it did, what it is compared against, his own guess of the number, how many cases, and who checks. Three such sentences are drafted.",
                 "to": "test", "toLabel": "What would make it a test"},
            ],
        },
        "further": [["lacks", "What the store does not have"], ["test", "What would make it a test"], ["whose", "Whose to decide"],
                    ["trust", "How far to trust this"], ["method", "How it was run"]],
        "oneFile": {"src": old["oneFile"]["src"]},
        "experiments": experiments,
        "blocks": tail,
    }

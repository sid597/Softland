"""The page's typed figures. Every number is copied from a run's RESULT file,
named in the figure's `src`. Edit here, then run build.py."""

R = "runs/"


def chip(kind, t, note=None):
    d = {"chip": kind, "t": t}
    if note:
        d["note"] = note
    return d


def data():
    blocks = []

    # ---------- storing in a different way than files ----------
    blocks.append({
        "sheet": "Get understanding on how storing in different way than files can work out",
        "title": "In, and back out",
        "prose": [
            "Every file of the repository at one commit was sent into the store twice: once whole, as the value of one fact, and once cut into parts. Then a program that was given only the lane's id made the files again from reads, and each was held against git's own id for it.",
            "As parts, every text file came back. That was close to certain before the run: a cut that tiles a text gives the text back if the store returns each value as it was given. What the run does show is that nothing is lost over the wire and the store, and what does not fit.",
        ],
        "figures": [
            {"type": "table", "title": "What went in, and what came back with git's id",
             "head": [{"t": "what went in"}, {"t": "files", "num": True}, {"t": "parts", "num": True}, {"t": "facts", "num": True}, {"t": "acts", "num": True}, {"t": "came back"}],
             "rows": [
                 ["every file, each as one value", 3868, "", "14,937 sent", 96, chip("held-partly", "3,296 files", "17.9% of the bytes")],
                 ["every text file, as parts", 3551, 59752, 315118, 1239, chip("held-yes", "3,551 of 3,551")],
                 ["the kept trees, as parts", 135, 6097, 28239, 112, chip("held-yes", "135 of 135")],
                 ["the uses inside the kept trees", "", "30,653 things", 91959, 361, "not files"],
             ],
             "src": R + "pass-a/RESULT.md, " + R + "pass-b/RESULT.md, " + R + "cut-c/RESULT.md",
             "after": "The kept trees are the store, the wire, the command line, the runtime, Auth, their proofs and deps.edn."},
            {"type": "table", "title": "What did not fit, and the store's word for it",
             "head": [{"t": "what"}, {"t": "how many", "num": True}, {"t": "what happened"}],
             "rows": [
                 ["files that are not text", 317, "no value for bytes: half of the repository's bytes stayed outside"],
                 ["text files over 65,536 bytes, whole", 255, "refused by the gate, :value-too-large, or not sent"],
                 ["parts over 65,536 bytes, in the kept trees", 2, "both data files of one form each; cut further into chunks"],
                 ["Clojure and EDN files the parser could not cut", "5 of 814", "cut by lines in place of forms"],
                 ["the largest function of the kept trees", "64,053 bytes", "1,483 bytes under the limit on one value"],
             ],
             "src": R + "pass-a/RESULT.md, " + R + "pass-b/RESULT.md, " + R + "cutter/RESULT.md"},
            {"type": "table", "title": "What one file does, taken apart",
             "sub": "A view of the session, not a run. A file does seven jobs at once; in the store each is a thing of its own.",
             "head": [{"t": "the job a file does"}, {"t": "what does it in the store"}],
             "rows": [
                 ["a name (the path)", "a fact on the file's thing, :file/path"],
                 ["an order of forms", "a fact on each part, :part/order"],
                 ["a unit of loading (a namespace)", "still the file: the parts that point at it, in order"],
                 ["a unit of saving and of conflict", "a place: one thing and one key"],
                 ["a unit of permission", "a lane"],
                 ["a unit of reading", "a query: a place, a thing, a range, what points at a thing"],
                 ["a unit of history", "acts, in the lane's order"],
             ]},
        ],
    })

    # ---------- how much can extraction work ----------
    blocks.append({
        "sheet": "How much can file → DB extraction can work?",
        "title": "How far extraction goes",
        "prose": [
            "How much the store knows about code is a scale, and each step up needs something that knows the language. Text and parts ask nothing about meaning and are complete. Names and uses are exact where a tool exists. A declared model is design work, case by case.",
        ],
        "figures": [
            {"type": "table", "title": "The steps, and how far each went tonight",
             "head": [{"t": "step"}, {"t": "what does the knowing"}, {"t": "how far it went"}],
             "rows": [
                 ["bytes", "nothing", chip("held-no", "not at all", "the store has no value for bytes")],
                 ["text", "nothing", chip("held-yes", "every text file", "as parts; whole only under 65,536 bytes")],
                 ["named parts", "a parser", chip("held-yes", "809 of 814 files", "1,226 forms in the kept source, each with a kind and a name")],
                 ["relations", "clj-kondo", chip("held-yes", "30,133 uses, 567 requires", "79.2% of the uses point outside the kept trees")],
                 ["a declared model", "a maker written for each case", chip("held-partly", "three cases", "see the next section")],
                 ["code that the medium runs", "", chip("held-no", "not tried")],
             ],
             "src": R + "cutter/RESULT.md, " + R + "relations/RESULT.md, " + R + "pass-e/RESULT.md"},
            {"type": "stacks", "title": "The kept source, by bytes: 836,406 in 48 files",
             "sub": "A third of the source is explanation: docstrings are 35.4% of its bytes.",
             "legend": [["s1", "code"], ["s2", "docstrings"], ["sq", "comments and blank lines between forms"]],
             "rows": [
                 {"name": "computation", "small": "1,041 forms", "end": "639,746",
                  "segs": [{"v": 464040, "cls": "s1", "label": "464,040", "name": "bytes of code"}, {"v": 175706, "cls": "s2", "label": "175,706", "name": "bytes of docstrings"}]},
                 {"name": "ns forms", "small": "48 forms", "end": "114,729",
                  "segs": [{"v": 20368, "cls": "s1", "label": "20,368", "name": "bytes of requires and the rest"}, {"v": 94361, "cls": "s2", "label": "94,361", "name": "bytes of docstrings"}]},
                 {"name": "values and tables", "small": "119 forms", "end": "62,137",
                  "segs": [{"v": 36054, "cls": "s1", "label": "36,054", "name": "bytes of values"}, {"v": 26083, "cls": "s2", "label": "26,083", "name": "bytes of docstrings"}]},
                 {"name": "between forms", "small": "1,232 gaps", "end": "17,529",
                  "segs": [{"v": 17529, "cls": "sq", "label": "17,529", "name": "bytes of comments and blank lines"}]},
             ],
             "opt": {"max": 639746},
             "src": R + "pass-e/RESULT.md and summary.edn",
             "after": "18 other forms (declare, alter-meta!) hold 2,265 bytes and are not drawn."},
        ],
    })

    # ---------- CRUD against pure code in data ----------
    blocks.append({
        "sheet": "Having clarity on how smth I understand can be CRUD vs having pure code in data",
        "title": "What is data by its form, and where the changes go",
        "prose": [
            "The session's reading of the two words: under CRUD the store holds the fact and code is made from it; under pure code in data the store holds the text. A program sorted every definition of the kept source by its form, and a second reader who had only the rule agreed on 100 of 100.",
            "A tenth of the definitions is data by its form. But over the 96 commits of the history that change this source, that tenth is not where little happens: the tables that declare the model are changed three times as often as computation, and mostly as code.",
        ],
        "grid": True,
        "figures": [
            {"type": "bars", "title": "1,160 definitions, by what they are",
             "rows": [
                 {"name": "computation", "small": "defn, defmacro, a module, any other def", "value": 1041, "label": "1,041 · 89.7%"},
                 {"name": "values", "small": "a number, a text, a plain map", "value": 101, "label": "101 · 8.7%"},
                 {"name": "tables with code inside", "small": "a written-out map that holds calls", "value": 14, "label": "14 · 1.2%"},
                 {"name": "computed values", "small": "arithmetic over numbers", "value": 4, "label": "4 · 0.3%"},
             ],
             "src": R + "pass-e/RESULT.md"},
            {"type": "bars", "title": "The 119 that are data by their form, by what their names say",
             "sub": "Sorted by name by the session, not by a reading of each one. The first three are the store's description of itself: 70 of the 119.",
             "rows": [
                 {"name": "limits", "small": "max-facts, max-value-bytes", "value": 28, "label": "28"},
                 {"name": "the model: rules, shapes, keys", "small": "13 of the 14 tables", "value": 25, "label": "25"},
                 {"name": "the words the system says", "small": "answers, could-nots, because", "value": 17, "label": "17"},
                 {"name": "names, patterns, ends of ranges", "small": "cookie-name, token-pattern", "value": 30, "label": "30", "quiet": True},
                 {"name": "times: a wait, a cadence", "small": "ping-ms, connect-ms", "value": 12, "label": "12", "quiet": True},
                 {"name": "named a default by the code itself", "small": "an opener can give another", "value": 7, "label": "7", "quiet": True},
             ],
             "src": R + "pass-e/RESULT.md, the list of the 119",
             "after": "The code keeps a number in one of three places by who may change it: a limit of the floor in a def, a default that whoever opens the store can give, and a lane's settings as facts."},
            {"type": "bars", "title": "Changes for each 100 parts, over 96 commits",
             "sub": "A part changed in five commits counts five times.",
             "rows": [
                 {"name": "ns forms", "small": "48 parts, 403 changes", "value": 840, "label": "840"},
                 {"name": "tables with code inside", "small": "14 parts, 85 changes", "value": 607, "label": "607"},
                 {"name": "values", "small": "101 parts, 205 changes", "value": 203, "label": "203"},
                 {"name": "computation", "small": "1,041 parts, 2,079 changes", "value": 200, "label": "200"},
             ],
             "src": R + "change-rate/RESULT.md"},
            {"type": "stacks", "title": "Of the changes to each class, how many touched only the prose",
             "sub": "Prose only: the docstring changed and nothing else in the form.",
             "legend": [["s2", "docstring only"], ["s1", "code"], ["sq", "comments and blank only"]],
             "rows": [
                 {"name": "ns forms", "end": "74.7% prose", "segs": [{"v": 74.7, "cls": "s2", "label": "74.7%", "name": "docstring only"}, {"v": 25.3, "cls": "s1", "label": "25.3%", "name": "code"}]},
                 {"name": "values", "end": "63.4% prose", "segs": [{"v": 63.4, "cls": "s2", "label": "63.4%", "name": "docstring only"}, {"v": 36.6, "cls": "s1", "label": "36.6%", "name": "code"}]},
                 {"name": "computation", "end": "55.4% prose", "segs": [{"v": 55.4, "cls": "s2", "label": "55.4%", "name": "docstring only"}, {"v": 44.3, "cls": "s1", "label": "44.3%", "name": "code"}, {"v": 0.3, "cls": "sq", "label": "0.3%", "name": "comments and blank only"}]},
                 {"name": "tables", "end": "17.6% prose", "segs": [{"v": 17.6, "cls": "s2", "label": "17.6%", "name": "docstring only"}, {"v": 75.3, "cls": "s1", "label": "75.3%", "name": "code"}, {"v": 7.1, "cls": "sq", "label": "7.1%", "name": "comments and blank only"}]},
             ],
             "src": R + "change-rate/RESULT.md",
             "after": "One merge carries 895 of the 1,604 prose-only changes. Without the three largest commits, prose-only is 31.8% of the changes to computation."},
            {"type": "table", "title": "Three cases: the store holds the fact, and the code is made from it",
             "sub": "The facts sit in a lane of their own. A maker, written for each case, reads them and writes the definition's text.",
             "head": [{"t": "case"}, {"t": "facts", "num": True}, {"t": "the made text"}, {"t": "a change, as facts"}, {"t": "what then happened"}],
             "rows": [
                 ["the six limits", 23, chip("held-yes", "the same bytes"), "max-facts to 300: one fact", "6 of 754 checks fail, the same six as when the text was changed"],
                 ["the store's keys", 43, chip("held-yes", "the same bytes"), "one key's \"written again\" to false: one fact", "2 of 754 fail: who may write a setting had changed"],
                 ["the command line's commands", 185, chip("held-partly", "the same forms", "6,100 bytes against 6,188: a line break is no fact"), "a new command: 7 facts", "it ran from the tree out of the store"],
             ],
             "src": R + "pass-e/RESULT.md, part 2",
             "after": "What stayed code in the maker: the form of a definition, the order and padding inside a map, and every piece of code inside a table. And one fact changed what the gate does: such a fact is not a description."},
            {"type": "table", "title": "The parts changed most often",
             "head": [{"t": "part"}, {"t": "what it is"}, {"t": "changes", "num": True}, {"t": "as code", "num": True}],
             "rows": [
                 ["the ns form of softland.store.act", "wiring and the namespace's docstring", 26, 1],
                 ["act/shapes", "a table: the act's shape, declared as data", 18, 16],
                 ["declaration/rule-checks", "a table: each rule and its check", 18, 13],
                 ["declaration/store-keys", "a plain map: the store's own keys", 16, 10],
             ],
             "src": R + "change-rate/RESULT.md"},
        ],
    })

    # ---------- optimise for building ----------
    W = "two-writers/RESULT.md"
    blocks.append({
        "sheet": "How do I optimise for building in softland",
        "title": "Two writers on one file",
        "prose": [
            "Two runs of one agent each read a part of one file, and then each wrote. Six cases, each beside what git does with the same two edits. Git was run three ways: by lines, with a file for each part and the order in the files' names, and with the order kept in one file.",
            "Git protects a writer who does nothing. The store protects only a writer who names the fact that it read, only inside one lane, and only where the lane already holds the place. Nothing stops and no text is destroyed, since the log keeps both. What is lost is the knowledge that two writers disagreed.",
        ],
        "figures": [
            {"type": "table", "title": "Six cases, by where the two writers wrote",
             "head": [{"t": "case"}, {"t": "git, by lines"}, {"t": "git, a file for each part"}, {"t": "one shared lane, place empty"}, {"t": "one shared lane, place held"}, {"t": "a lane each"}],
             "rows": [
                 ["1 · two functions far apart", chip("both", "merged"), chip("both", "merged"), chip("both", "both taken"), chip("both", "both taken"), chip("both", "both taken")],
                 ["2 · the same function", chip("stops", "stops"), chip("stops", "stops"), chip("lost", "both taken", "the first sent is lost, with no word"), chip("refused", "second refused", ":replaced-fact-not-current"), chip("lost", "both taken", "the nearer lane is read, with no word")],
                 ["3 · both add at the end", chip("stops", "stops"), chip("both", "merged", "order in the names; stops when the order is in one file"), chip("held-partly", "both taken", "no fact decides the order"), "", chip("both", "both taken")],
                 ["4 · two neighbours", chip("both", "merged"), chip("both", "merged"), chip("both", "both taken"), chip("both", "both taken"), chip("both", "both taken")],
                 ["5 · one renames, one calls the old name", chip("lost", "merged, broken"), chip("lost", "merged, broken"), chip("lost", "broken"), chip("lost", "broken"), chip("lost", "broken")],
                 ["6 · the second names nothing it replaces", chip("stops", "stops"), chip("stops", "stops"), chip("lost", "as case 2"), chip("lost", "both taken", "the careless one is read, in both orders of sending"), chip("lost", "as case 2")],
             ],
             "src": R + W,
             "after": "Each case ran once. In the repository's own history one merge had both sides change the same Clojure files: both changed the same part in 7 files, and git, by lines, stopped in 2 and merged 5 with no word. A part is finer than a file and coarser than a line."},
            {"type": "bars", "title": "What 90 commits write into an append-only store, by grain",
             "sub": "Bytes written if each changed unit is written again whole. The diff is what git's own patch adds.",
             "rows": [
                 {"name": "whole files", "small": "each changed file again", "value": 13183784, "label": "13.2 MB · 8.2×"},
                 {"name": "parts", "small": "each changed part again", "value": 5717843, "label": "5.7 MB · 3.5×"},
                 {"name": "parts, docstring apart", "small": "the docstring a fact of its own", "value": 4910109, "label": "4.9 MB · 3.0×"},
                 {"name": "the diff's added lines", "small": "what git's patch holds", "value": 1614365, "label": "1.6 MB · 1×", "quiet": True},
             ],
             "src": R + "change-rate/RESULT.md, section 9"},
        ],
    })


    # ---------- the loop ----------
    D_ = "pass-d/RESULT.md"
    blocks.append({
        "sheet": "How do I optimise for building in softland",
        "title": "The loop: a change, the tree out, a proof",
        "prose": [
            "The kept trees went into a lane called base, and a second lane, work, was laid over it. A change is an act in work. The tree is brought out through both lanes, and the store's proofs are run in it.",
            "The tree from the store builds: the store's four pure proofs and the door's proof give the same counts in it as in a clean checkout (125, 754, 297, 75 and 292 passed, none failed). Each of three changes was one act, and each was seen by the proofs.",
        ],
        "grid": True,
        "figures": [
            {"type": "table", "title": "Three changes, each one act",
             "head": [{"t": "the change"}, {"t": "the act answered in", "num": True}, {"t": "what the proofs said"}],
             "rows": [
                 ["max-facts from 256 to 300", "282 ms", "6 of 754 checks fail: the ones that hold the limit's number"],
                 ["next-stamp made to give one more", "171 ms", "25 of 754 fail, and 2 of the permission proof's 75"],
                 ["a function added to stamp.clj", "211 ms", "1 of 754 fails: a check that counts that namespace's functions"],
             ],
             "src": R + D_,
             "after": "Each was set back, and the tree was git's again."},
            {"type": "bars", "title": "Where the time of a turn goes",
             "sub": "Three turns with the machine's load at 26 on four cores, so every time is an upper bound. Bars at the middle of each range.",
             "rows": [
                 {"name": "the smallest proof", "small": "a fresh JVM each time", "value": 10.4, "label": "7 to 14 s"},
                 {"name": "the whole tree out", "small": "16 reads, 28,239 places", "value": 7.6, "label": "5 to 10 s"},
                 {"name": "one file out", "small": "81 reads: one for each part", "value": 1.6, "label": "1.2 to 2.0 s"},
                 {"name": "the act", "small": "the change itself", "value": 0.07, "label": "47 to 93 ms"},
             ],
             "src": R + D_,
             "after": "A turn is 13 to 24 s. The act is under 1% of it. The cost of a turn is the build, as it is with files."},
            {"type": "table", "title": "Three ways to take a change back, and what is wrong with each",
             "head": [{"t": "what was done"}, {"t": "what a read then gives"}, {"t": "what is wrong"}],
             "rows": [
                 ["the base's text written again in work", "the right text", "the place is still work's: a later change of the base stays hidden behind it"],
                 ["a retract in work", "nothing here", "the base's text does not come back; the file could not be made (:a-part-without-text)"],
                 ["a read through base alone", "the base's text", "drops every change of work, not one"],
             ],
             "src": R + D_,
             "after": "The store has no fact that says: this lane holds nothing here, look below."},
            {"type": "table", "title": "A read kept live",
             "head": [{"t": "the watch"}, {"t": "the change arrived after", "num": True}],
             "rows": [
                 ["on one place", "230 to 260 ms"],
                 ["on the whole lane", "230 to 260 ms"],
             ],
             "src": R + D_,
             "after": "It pushes a place, not a file: to make one file again the program still reads the file's other parts."},
        ],
    })

    # TRIAL-BLOCK

    # ---------- generalisation ----------
    O_ = "other-repos/RESULT.md"
    blocks.append({
        "sheet": "There is generalisation to be derived from this work vs future work",
        "title": "What is Softland's own, and what is shared",
        "prose": [
            "The same count was run over the most recent commits of six public Clojure repositories, to see which of the night's numbers describe code and which describe this repository.",
            "Softland's own: that half of the changes to a function are changes of its prose, and that plain values change as often as computation. Shared, as far as six repositories can say: a small share of the definitions is data by its form, and where a repository has tables that declare things, they change faster than its computation.",
        ],
        "grid": True,
        "figures": [
            {"type": "bars", "title": "Of the changes to computation, the share that touched only the docstring",
             "rows": [
                 {"name": "Softland", "small": "96 commits", "value": 55.4, "label": "55.4%"},
                 {"name": "ring", "small": "45 commits", "value": 14.7, "label": "14.7%", "quiet": True},
                 {"name": "next-jdbc", "small": "37 commits", "value": 13.6, "label": "13.6%", "quiet": True},
                 {"name": "clj-kondo", "small": "153 commits", "value": 2.9, "label": "2.9%", "quiet": True},
                 {"name": "malli", "small": "59 commits", "value": 2.8, "label": "2.8%", "quiet": True},
                 {"name": "penpot", "small": "300 commits", "value": 1.7, "label": "1.7%", "quiet": True},
                 {"name": "sci", "small": "262 commits", "value": 0.7, "label": "0.7%", "quiet": True},
             ],
             "src": R + O_,
             "after": "ring's 14.7% is 2.9% without the version text of its project file, which the rule reads as a docstring."},
            {"type": "bars", "title": "Values and tables, of all definitions",
             "rows": [
                 {"name": "penpot", "value": 15.5, "label": "15.5%", "quiet": True},
                 {"name": "Softland", "value": 10.3, "label": "10.3%"},
                 {"name": "next-jdbc", "value": 7.0, "label": "7.0%", "quiet": True},
                 {"name": "ring", "value": 5.6, "label": "5.6%", "quiet": True},
                 {"name": "clj-kondo", "value": 5.5, "label": "5.5%", "quiet": True},
                 {"name": "sci", "value": 4.4, "label": "4.4%", "quiet": True},
                 {"name": "malli", "value": 1.8, "label": "1.8%", "quiet": True},
             ],
             "src": R + O_},
            {"type": "bars", "title": "Tables against computation: changes for each part, as a ratio",
             "sub": "Only the repositories with enough tables to count.",
             "rows": [
                 {"name": "clj-kondo", "value": 3.22, "label": "3.2 times", "quiet": True},
                 {"name": "Softland", "value": 3.04, "label": "3.0 times"},
                 {"name": "penpot", "value": 1.20, "label": "1.2 times", "quiet": True},
                 {"name": "sci", "value": 1.19, "label": "1.2 times", "quiet": True},
             ],
             "src": R + O_,
             "after": "The limits: six repositories, windows from seven weeks to twenty months, a rule that reads form and not meaning, and no row checked by hand."},
            {"type": "table", "title": "Six questions that any import answers",
             "sub": "A view of the session, not a run.",
             "head": [{"t": "the question"}, {"t": "for code"}],
             "rows": [
                 ["the cut: what is one thing", "a parser gives it exactly"],
                 ["identity over time: what makes it the same thing tomorrow", "three rules ran; none is free"],
                 ["order: where it stands among its neighbours", "has meaning in Clojure; failed its first two-writer case"],
                 ["references: what points at what", "exact where a tool knows the language"],
                 ["the way back out", "not optional: the tools want files, and a build checks it"],
                 ["where the truth lives while both forms exist", "git, tonight"],
             ]},
        ],
    })

    # ---------- what the store lacks ----------
    blocks.append({
        "sheet": None,
        "title": "What the store does not have for this use",
        "prose": [
            "Each line was met in a run. None is a fault of the store against its own page; several are on that page already, under what cannot be got back and what is not decided. They are what this use asks of it.",
        ],
        "figures": [
            {"type": "table", "title": "Wanted, what the store has today, and what it cost in the night",
             "head": [{"t": "what this use wanted"}, {"t": "what the store has today"}, {"t": "what it cost"}],
             "rows": [
                 ["a value that is bytes", "no value for bytes", "317 files, half of the repository's bytes, stayed outside"],
                 ["write this unless the place holds something", "a fact that names nothing to replace becomes current", "67,858 reads before 25,386 facts; two parts with one order number; a covered fact lost with no word"],
                 ["to replace or take away a fact of the base from a lane above", "a fact of the base can only be covered", "a careful writer in a fresh lane is no better protected than a careless one"],
                 ["a check of what an act says it read", "what its maker says that it saw; no gate checks it, no read gives it back", "the one read that showed a clash showed it only for acts that carried it"],
                 ["the places that two lanes both hold", "a read for one place that the asker already knows", "a reader must know beforehand where to look"],
                 ["the tree as it was at a stamp", "the current fact at each place", "every act of a lane read and applied in order, for one past tree"],
                 ["a change of more than 256 facts taken whole", "an act is the unit taken whole", "40 to 46 of 97 commits were more than one act: a reader between two sees half a commit"],
                 ["what nothing points at", "a read of what points at one thing", "1,043 reads and 18.4 s for the unused definitions"],
                 ["find by text, or by the start of a path", "reads by place, thing, range, and what points at a thing", "every find read all of the lanes: 16 reads, 28,239 places, 5.1 MB"],
                 ["a read that asks two keys at once", "one key for each read", "the part named so of this file cannot be asked"],
                 ["to find a lane again", "a read of one named lane", "a lane whose id the program lost was lost; the run was made again"],
                 ["an order for two parts with one order number", "no rule", "the file came out in two orders from two readers"],
                 ["to take a covering fact away, so the lane below shows again", "a retract, which holds the place as nothing here", "the file could not be made; the only way back is to write the lower lane's text again"],
             ],
             "src": "the report, with the store's own words and the run for each line"},
        ],
    })

    # ---------- the guesses ----------
    G = lambda n, g, ran, c: [n, g, ran, c]
    blocks.append({
        "sheet": None,
        "title": "The session's guesses, each written before its run",
        "prose": [
            "Twenty guesses. An outside view pointed out that several could not fail, so those are marked: they follow from how the store or git is specified and say nothing about anyone's judgment.",
            "Over the ones that could fail, the session was right about how much of the code is data by its form, how far the tools reach and the size of the diff, and wrong about almost every cost.",
        ],
        "figures": [
            {"type": "table", "title": "Guess, what ran, and whether it held",
             "head": [{"t": "", "num": True}, {"t": "the guess, short"}, {"t": "what ran"}, {"t": ""}],
             "rows": [
                 G(1, "at least 99% of text files come back from parts; at most five forms over the limit", "3,551 of 3,551; two parts over, both data", chip("held-yes", "held", "the first half could not fail")),
                 G(2, "at least 98% of Clojure files are cut by the parser", "809 of 814", chip("held-yes", "held")),
                 G(3, "the median commit writes 30 facts or fewer; a move costs the name rule over 20 times", "99 and 148 facts; 18.5 times", chip("held-no", "not held")),
                 G(4, "the tree from the store passes the same proofs; a turn under 15 s", "the same counts; 13 to 24 s under load", chip("held-partly", "partly", "the proofs could not fail; the time did not hold")),
                 G(5, "10 to 20% of definitions are values and tables; computation over 85% of the bytes", "10.3%; 76.5% of the bytes", chip("held-partly", "partly")),
                 G(6, "60% or more of the uses point outside", "79.2%", chip("held-yes", "held")),
                 G(7, "70% or more of the program's lines know no format", "77.6%, by the session's own sorting", chip("held-yes", "held", "weakly")),
                 G(8, "the id as content: past trees by reads alone; 1.5 to 3 times the facts", "yes; half as many facts", chip("held-partly", "partly", "the first half could not fail")),
                 G(9, "the second turn: a runtime made from the tree out of the store takes the code in and gives it back", "three times yes: it started, took 112 acts, gave git's ids back", chip("held-construction", "could hardly fail", "the first tree was already git's")),
                 G(10, "the six two-writer cases, cell by cell", "every cell as guessed", chip("held-construction", "could not fail")),
                 G(11, "tables change at least twice as often as computation; values less often", "3.0 times; values equal", chip("held-partly", "partly")),
                 G(12, "at least 30% of the changes to computation are prose only", "55.4%; 31.8% without the three largest commits", chip("held-yes", "held")),
                 G(13, "the trial: both agents finish; the store's agent takes at least twice the time", "G13-RAN", chip("held-partly", "G13-CHIP")),
                 G(14, "a median commit's changed parts are under 15% of its files' bytes", "37.5%", chip("held-no", "not held")),
                 G(15, "whole files 5 to 9 times the diff; parts 2 to 4 times; prose apart 55 to 75% of parts", "8.2; 3.5; 86%", chip("held-partly", "partly", "three of four")),
                 G(16, "other repositories: values and tables 5 to 15%; prose only under 15%", "three of six; six of six", chip("held-partly", "partly")),
                 G(17, "git with a file for each part stops in case 2 alone", "as guessed", chip("held-construction", "could not fail")),
                 G(18, "own merges: different files in at least 70%", "2 of 3 merges", chip("held-no", "not held", "three merges are no rate")),
                 G(19, "a second rater agrees on at least 90 of 100", "100 of 100", chip("held-yes", "held")),
                 G(20, "the matcher is right in 98, 95, 80 of 100 by rung", "50 of 50; 46 of 50; and 42 of 50 were gaps", chip("held-partly", "partly", "for gaps the question has no sense")),
             ],
             "src": "LOG.md (each guess at its time) and the report's table"},
        ],
    })

    # ---------- research ----------
    blocks.append({
        "sheet": None,
        "title": "What research could come of it",
        "prose": [
            "The test the session used: a sentence that could have turned out false, a way of checking it that someone else can repeat, and people outside the project who did not already know the answer. From tonight's runs as they are, none. The storage results could not have failed, the counts are from one repository, and nobody read a paper in full.",
        ],
        "figures": [
            {"type": "table", "title": "Six kinds of thing, and the session's view of each",
             "sub": "A view of the session, not a run.",
             "head": [{"t": "what"}, {"t": "the view"}, {"t": "what it would take"}],
             "rows": [
                 ["knowledge for building Softland", chip("held-yes", "yes, now", "the real yield"), "nothing more: the list of what the store lacks, the gap, the grain, the three zones"],
                 ["a measurement: where do changes go", chip("held-partly", "perhaps"), "git alone, days. Only the half about tables survived six other repositories, and the field that mines repositories has to be read first"],
                 ["a controlled comparison: what a write is checked against", chip("held-partly", "the one with a real claim"), "six to ten weeks and about 2,400 paid runs. It could come out against the store. Spending is Sid's to decide"],
                 ["an essay on a system that holds its own source", chip("held-no", "not yet"), "two or three months of the store as the place of truth for real work"],
                 ["a benchmark", chip("held-no", "no"), ""],
                 ["the way of working: a guess before each run, an outside view that sorts what could fail", chip("held-partly", "keep as practice"), "one night is no evidence for a method"],
             ],
             "src": "the report, and runs/related-work/VIEW.md"},
        ],
    })

    return {
        "meta": {
            "kicker": "Experiment Sheet 1 · run 5 to 6 December 2026 · subject: commit 26937a0e",
            "lede": [
                "Softland's own code was put into Softland's store, read, changed, brought back out and built, in a store that ended with the night's container. This page shows what that looked like and what was counted. The report beside it says what the session makes of it.",
            ],
            "footer": "Every number is from a run of the night and names its file under src/proposal/code-in-softland-2026-12-05/. One repository, one machine, one run of each thing unless said. Views are marked as views.",
        },
        "sheet": {"look": "Curious what it would look like"},
        "findings": [
            {"t": "The code sits in the store as text and comes back as the same files.",
             "d": "3,551 text files went in as 59,752 parts and came back with git's id for each. The tree from the store built and passed the store's proofs.",
             "how": "Ran. It could hardly have failed: a cut that tiles a text gives the text back."},
            {"t": "Half of the changes to a function here are changes of its words.",
             "d": "Over 96 commits, 57% of the changed parts changed in the docstring alone. Docstrings are 35% of the source's bytes.",
             "how": "Ran. Softland's own habit: under 15% in six other repositories."},
            {"t": "The tables that hold code change three times as often as computation.",
             "d": "14 of 1,160 definitions. They are changed mostly as code, and two of them are among the four most-changed parts of the tree.",
             "how": "Ran. The same direction in three other repositories, at 1.2 to 3.2 times."},
            {"t": "A part is finer than a file and coarser than a line.",
             "d": "In the one real merge where both sides changed the same files, both changed the same part in 7 files. Git stopped in 2 and merged 5 with no word.",
             "how": "Ran, on one merge."},
            {"t": "In a lane that two writers share, the careless writer wins.",
             "d": "A write that names nothing it replaces becomes current, in both orders of sending. The writer who named what it read is the one refused.",
             "how": "Ran once each. It follows from the store's own model page."},
            # TRIAL-FINDING
            {"t": "The store lacks a dozen things for this use.",
             "d": "A write that holds only if the place is empty, a read as of a stamp, a way to take a covering fact away, a find by text, and more. Each was met in a run.",
             "how": "Ran and read. Several are on the store's own page as not built."},
        ],
        "oneFile": {
            "src": R + "pass-b/one-file.edn: the facts as sent, and each thing as a read gave it back",
            "prose": [
                "One small file of the store's own source, three ways. In git it is a name and bytes. As one value it is one thing with four facts, and the whole text is one of them. As parts it is five things: the file, and one for each top-level form and each gap between forms. Pick a part to see its facts.",
            ],
        },
        "blocks": blocks,
    }

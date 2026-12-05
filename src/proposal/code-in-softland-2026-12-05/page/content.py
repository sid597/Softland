"""The page's typed figures. Every number is copied from a run's RESULT file,
named in the figure's `src`. Edit here, then run build.py.

Second form, after the examiner (LOG.md, 21:37): the trial, the count of what
a change to declared data is made of, the recount by byte, and each number or
claim that the examiner's findings changed."""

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
             "after": "The kept trees are the store, the wire, the command line, the runtime, Auth, their proofs and deps.edn. The compare held the id of each file's content, and not its mode."},
            {"type": "table", "title": "What did not fit, and the store's word for it",
             "head": [{"t": "what"}, {"t": "how many", "num": True}, {"t": "what happened"}],
             "rows": [
                 ["files that are not text", 317, "no value for bytes: half of the repository's bytes stayed outside"],
                 ["text files over 65,536 bytes, whole", 255, "refused by the gate, :value-too-large, or not sent"],
                 ["parts over 65,536 bytes, in the kept trees", 2, "both data files of one form each; cut further into chunks"],
                 ["Clojure and EDN files the parser could not cut", "5 of 814", "cut by lines in place of forms"],
                 ["the largest function of the kept trees", "64,053 bytes", "1,483 bytes under the limit on one value"],
                 ["a file's mode", "13 links, 22 executables", "the program wrote no fact for it: a symbolic link comes out as a plain file that holds the link's path"],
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
                 ["a unit of permission", "permissions, as facts of their own; today a permission's default group is a lane"],
                 ["a unit of reading", "a query: a place, a thing, a range, what points at a thing"],
                 ["a unit of history", "acts, in the lane's order"],
             ],
             "after": "A lane is the store's unit of order: “What one gate puts in order is a lane”. Two lanes over one base gave two versions of the code at once, with no copy of what they share."},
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
                 ["relations", "clj-kondo", chip("held-yes", "70,109 uses on 30,133 edges", "and 567 requires. From the kept source alone 79.2% of the uses point outside it; from all of the kept trees, proofs included, 59.0%")],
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
             "after": "18 other forms (declare, alter-meta!) hold 2,265 bytes and are not drawn. Code here is a class's bytes less its docstrings' bytes, and the third row adds values, computed values and tables: four of the numbers are sums made from the summary's."},
        ],
    })

    # ---------- CRUD against pure code in data ----------
    blocks.append({
        "sheet": "Having clarity on how smth I understand can be CRUD vs having pure code in data",
        "title": "What is data by its form, and what is done to it",
        "prose": [
            "The session's reading of the two words: under CRUD the store holds the fact and code is made from it; under pure code in data the store holds the text. It is the session's reading and no more, and this is the line of the sheet that the night answered least. A program sorted every definition of the kept source by its form. A second reader, given the rule and 100 forms and not the program's answers, agreed on 100 of 100: the rule is applied as a reader applies it, which does not make it the right reading of CRUD.",
            "A tenth of the definitions is data by its form, and over the 96 commits that change this source it takes a tenth of the changes. Part for part the tables that hold code are changed three times as often as computation, and mostly as code. Most of that factor is size: byte for byte it is 1.2.",
            "What is done to this data is done to its rows. A count that was added after the examiner, with a guess written before it: of 140 changes of code to these definitions, 129 added, removed or changed rows.",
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
             "src": R + "pass-e/by-name.tsv, one row for each of the 119",
             "after": "The sorting has weak rows: version, everyone and system stand under names and read like words of the model. The code keeps a number in one of three places by who may change it: a limit of the floor in a def, a default that whoever opens the store can give, and a lane's settings as facts."},
            {"type": "bars", "title": "Changes for each 100 parts, over 96 commits",
             "sub": "A part changed in five commits counts five times.",
             "rows": [
                 {"name": "ns forms", "small": "48 parts, 403 changes", "value": 840, "label": "840"},
                 {"name": "tables with code inside", "small": "14 parts, 85 changes", "value": 607, "label": "607"},
                 {"name": "values", "small": "101 parts, 205 changes", "value": 203, "label": "203"},
                 {"name": "computation", "small": "1,041 parts, 2,079 changes", "value": 200, "label": "200"},
             ],
             "src": R + "change-rate/RESULT.md"},
            {"type": "bars", "title": "The same changes, for each 1,000 bytes that the class holds",
             "sub": "A table is the larger thing: 1,532 bytes on average against a function's 615.",
             "rows": [
                 {"name": "values", "small": "39,881 bytes", "value": 5.14, "label": "5.1"},
                 {"name": "tables with code inside", "small": "21,449 bytes", "value": 3.96, "label": "4.0"},
                 {"name": "ns forms", "small": "114,729 bytes", "value": 3.51, "label": "3.5"},
                 {"name": "computation", "small": "639,746 bytes", "value": 3.25, "label": "3.3"},
             ],
             "src": R + "change-rate/by_byte.py, from the two result files",
             "after": "So the factor of 3.0 part for part is 1.2 byte for byte. For changes of code alone it is 2: tables 3.0 for each 1,000 bytes, computation 1.4. Two of the fourteen tables, act/shapes and rule-checks, carry 36 of the 85 changes. All data by form together is 9.7% of the forms and takes 11.4% of the changes; computation takes 78%."},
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
            {"type": "stacks", "title": "140 changes of code to the data by form, by what changed",
             "sub": "Each change sorted by what differs between the text before and the text after. A row is one entry of a map, or one item of a vector or a set.",
             "legend": [["s3", "rows, all of them plain data"], ["s2", "rows, where a changed row names a function"], ["s1", "rows, where a changed row holds code"], ["sq", "one plain value, the rows' fields, the kind of the whole"]],
             "rows": [
                 {"name": "values", "small": "65 of 75: plain rows", "end": "75",
                  "segs": [{"v": 65, "cls": "s3", "label": "65", "name": "rows added, removed or changed, all of them plain data"},
                           {"v": 1, "cls": "s2", "label": "1", "name": "a changed row names a function"},
                           {"v": 1, "cls": "s1", "label": "1", "name": "a changed row holds code"},
                           {"v": 8, "cls": "sq", "label": "8", "name": "one plain value 4, the rows' fields 3, the kind of the whole 1"}]},
                 {"name": "tables with code inside", "small": "54 of 64: code or a function's name", "end": "64",
                  "segs": [{"v": 8, "cls": "s3", "label": "8", "name": "rows added, removed or changed, all of them plain data"},
                           {"v": 16, "cls": "s2", "label": "16", "name": "a changed row names a function"},
                           {"v": 38, "cls": "s1", "label": "38", "name": "a changed row holds code"},
                           {"v": 2, "cls": "sq", "label": "2", "name": "the rows' fields"}]},
             ],
             "opt": {"max": 75},
             "src": R + "row-changes/tables.md",
             "after": "One more of the 140 is to a computed value. Over all 140: plain rows 73, a function's name 17, code 39, one plain value 5, the rows' fields 5, the kind of the whole 1. The builder read twelve by hand and agreed with all twelve; a key that is renamed counts as a row removed and a row added. 121 of the 140 are to twenty definitions, in one repository."},
            {"type": "table", "title": "Three cases: the store holds the fact, and the code is made from it",
             "sub": "The facts sit in a lane of their own. A maker, written for each case, reads them and writes the definition's text.",
             "head": [{"t": "case"}, {"t": "facts", "num": True}, {"t": "the made text"}, {"t": "a change, as facts"}, {"t": "what then happened"}],
             "rows": [
                 ["the six limits", 23, chip("held-yes", "the same bytes"), "max-facts to 300: one fact", "6 of 754 checks fail, the same six as when the text was changed"],
                 ["the store's keys", 43, chip("held-yes", "the same bytes"), "one key's “written again” to false: one fact", "2 of 754 fail: who may write a setting had changed"],
                 ["the command line's commands", 185, chip("held-partly", "the same forms", "6,100 bytes against 6,188: a line break is no fact"), "a new command: 7 facts", "it ran from the tree out of the store"],
             ],
             "src": R + "pass-e/RESULT.md, part 2",
             "after": "What stayed code in the maker: the form of a definition, the order and padding inside a map, and every piece of code inside a table. And one fact changed what the gate does: such a fact is not a description."},
            {"type": "table", "title": "The parts changed most often",
             "head": [{"t": "part"}, {"t": "what it is"}, {"t": "changes", "num": True}, {"t": "as code", "num": True}],
             "rows": [
                 ["the ns form of softland.store.act", "wiring and the namespace's docstring", 26, 1],
                 ["the ns form of record.rows", "wiring and the namespace's docstring", 21, 3],
                 ["act/shapes", "a table: the act's shape, declared as data", 18, 16],
                 ["declaration/rule-checks", "a table: each rule and its check", 18, 13],
             ],
             "src": R + "change-rate/RESULT.md",
             "after": "declaration/store-keys, a plain map of the store's own keys, has 16 (10 as code), in seventh place with two others."},
        ],
        "closing": [
            "The sheet's line begins “smth I understand”, and the session's rule was about brackets. The nearest the night comes to the line: a thing can be created, read, updated and deleted as records when what people do to it is done to its rows, and when what stands in a row is plain. For the store's keys, words, reasons and limits that is so: 69 of 75 changes. For the tables it is half so: rows come and go as rows, and what is in a changed row is a function or its name 54 of 64 times, so a record for such a row holds code as text, or points at code.",
            "What the count cannot say: which of these things Sid understands, and whether he would want to change them through anything but the code. Nobody asked him. It is the first question of the next sheet.",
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
                 ["6 · the second names nothing it replaces", chip("stops", "stops"), chip("stops", "stops"), chip("lost", "as case 2"), chip("lost", "the careless one is read", "sent last, both are taken and it covers; sent first, the careful one is refused"), chip("lost", "as case 2")],
             ],
             "src": R + W,
             "after": "Each case is one file and one run; cases 2, 3 and 6 also ran in the other order of sending. In the one real merge of this repository where both sides changed the same Clojure files (9 files), both changed the same part in 7; git, by lines, stopped in 2 and merged 5 with no word. Whether those five were wrong was not checked. A part is finer than a file and coarser than a line."},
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
             "sub": "A turn is an act, the tree out and one proof. Three turns, with the machine's load at 26 on four cores, so every time is on the high side. Bars at the middle of each range.",
             "rows": [
                 {"name": "the smallest proof", "small": "a fresh JVM each time", "value": 10.4, "label": "7 to 14 s"},
                 {"name": "the whole tree out", "small": "16 reads, 28,239 places", "value": 7.6, "label": "5 to 10 s"},
                 {"name": "one file out", "small": "81 reads: one for each part", "value": 1.6, "label": "1.2 to 2.0 s"},
                 {"name": "the act", "small": "the change itself", "value": 0.07, "label": "47 to 93 ms"},
             ],
             "src": R + D_ + " and log.edn",
             "after": "The three turns took 18.2, 14.3 and 18.9 s. The act is under 1% of each; the proof and its JVM 45, 50 and 72%; bringing the tree out of the store is the rest, and files do not have that cost. The proof in these turns is the smallest of the store's and cannot see the change: the one that can took minutes under that load. A second set of times on a quiet machine was not run."},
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

    # ---------- the trial ----------
    T_ = "trial/"
    TASKS = [{"t": ""}, {"t": "limit", "num": True}, {"t": "command", "num": True}, {"t": "rename", "num": True}]
    blocks.append({
        "sheet": "How do I optimise for building in softland",
        "title": "The trial: one agent with the store alone, one with files",
        "prose": [
            "The same three tasks in the same words, one run each. The store's agent had no file of the code. It had a command line over the store, made by a builder that evening: find the parts whose text matches, read a part, write a part, bring the tree out, check it. A script over its transcript confirms that it opened no file of the code.",
            "Both finished all three, by the same whole check: a check for the task and the store's four pure proofs. The conditions were not equal, by the session's own faults, so this says that it can be done and nothing about which is faster. What both spent most on was the same thing: the whole check, about five minutes each time.",
        ],
        "figures": [
            {"type": "table", "title": "Three tasks, both agents",
             "sub": "The tasks: the most facts that one act may hold goes from 256 to 300; the command line gets a new command, whoami; the function next-stamp is renamed. Seconds run from a task's start to its end; “in the check” is the part of them inside the whole check or waiting for it; characters are what the tools gave the agent; files changed are the files that differ from the start. No bars are drawn for the times: the conditions were not equal, and a picture would invite the comparison.",
             "head": TASKS,
             "rows": [
                 ["done, by the whole check", "both", "both", "both"],
                 ["seconds: files", 695, 653, 788],
                 ["seconds: store", 1000, 591, 380],
                 ["in the check: files", "none", 333, 317],
                 ["in the check: store", 465, 448, 289],
                 ["tool calls: files", 54, 22, 17],
                 ["tool calls: store", 32, 14, 8],
                 ["characters: files", 123218, 48216, 14320],
                 ["characters: store", 133230, 34096, 8646],
                 ["files changed: files", 9, 2, 5],
                 ["files changed: store", 9, 2, 6],
             ],
             "src": R + T_ + "measure-f.json and measure-s.json (measure.py over both transcripts), check-log.tsv, diffs/",
             "after": "By the clock, from first start to last end: 2,005 s for the file agent and 1,971 s for the store's, 33 minutes each. The file agent's second and third tasks overlap by five minutes. In its first task the file agent could run no whole check, since the session's wrapper was broken, and ran the four proofs itself, twice; the whole check ran later and passed. The store's agent waited 142 s and 151 s of its first two checks behind the file agent's."},
            {"type": "table", "title": "What the store's agent did in the store",
             "head": TASKS,
             "rows": [
                 ["calls of its command line", 65, 19, 21],
                 ["reads of the store", 685, 149, 76],
                 ["megabytes those reads gave", "31.6", "40.9", "10.3"],
                 ["parts read by id", 30, 6, 9],
                 ["facts written", 37, 4, 14],
                 ["acts", 27, 4, 9],
             ],
             "src": R + T_ + "bench-log-summary.txt (bench_log.py over bench-log.edn)",
             "after": "Over the three tasks: 105 calls, 83 MB read from the store to change a few kilobytes, 55 facts in 40 acts, none refused. Each find by text read the whole lane, since the store has no read by text. The rename kept the function's id: its text, its name, and the text of each part that used the old name."},
            {"type": "list", "title": "What was not equal",
             "sub": "So the times are no comparison of two ways of working.",
             "items": [
                 "The session's wrapper for the checks did not parse until 20:40. The file agent could run no check in its first task. The store's agent's first start could run no check at all and was thrown away.",
                 "The runtime was killed for lack of memory at 20:32. The store's agent started again from nothing at 20:47, with a wrapper that worked and most builders finished. The file agent had worked since 20:24 at a load of 10 to 26.",
                 "One lock for the whole check: the store's agent waited behind the file agent's checks.",
                 "Each call of the store's command line is a new JVM of 6 to 16 s.",
                 "One run each. A second run of either could differ by more than the two differ from each other.",
             ],
             "src": "LOG.md at 20:32, 20:40 and 21:37; " + R + T_ + "account-s-first-try.md"},
            {"type": "list", "title": "Read from the two trees, and from the store agent's account",
             "items": [
                 "The two agents made nearly the same changes. In the first task both raised max-act-bytes to 22,118,400 and :run-start-places to 300 by their own judgment, since the code's own words derive both from the limit. The second task's changes are the same, line for line. In the third the store's agent also renamed a keyword that the file agent left alone.",
                 "What the store's agent asked for at the end: a search narrowed by path or by a pattern to leave out, a write to many parts in one call (the rename was 9 calls, the limit 27), and a way to run one proof.",
                 "One fault of the bench showed: writing a markdown section back turned its kind into plain lines with no name.",
                 "A symbolic link comes out of the store as a plain file that holds the link's path.",
             ],
             "src": R + T_ + "diffs/ and account-s.md"},
            {"type": "list", "title": "An answer to the sheet's line, as far as the night reaches",
             "sub": "A view of the session, not a run. In the order of what each would save.",
             "items": [
                 "Most of a turn is the build, and the store adds the making of the files. Not run, and the session's guess for the next sheet: a process that stays up, holds the code, takes a changed part from a watch and loads it, and runs only the checks that reach that part. The two ends of that turn were measured: the act at 0.05 to 0.09 s and the push at 0.23 to 0.26 s. The whole build from the tree stays as the check that counts.",
                 "Reads that code asks for and the store lacks: a find by text, by the start of a path, by two keys at once; one file in one read.",
                 "For more than one writer: design how both are kept and how the conflict is raised. Sid gave the direction on 27 November, and no design exists. The first step is small and in Softland's own tools: the command line's write names nothing that it read.",
                 "Keep git as the place of truth until those reads and that design are there. Over files, the store gave tonight: who uses a thing as a read, two versions with no copy, a change pushed live, and work on parts with no file in front of the worker. It took away: a find by text, an undo, a file's mode, and git's merge of two changes that lie apart inside one function.",
             ]},
        ],
    })

    # ---------- generalisation ----------
    O_ = "other-repos/RESULT.md"
    blocks.append({
        "sheet": "There is generalisation to be derived from this work vs future work",
        "title": "What is Softland's own, and what is shared",
        "prose": [
            "The same count was run over the most recent commits of six public Clojure repositories, to see which of the night's numbers describe code and which describe this repository.",
            "Softland's own: that half of the changes to a function are changes of its prose. Part for part, also that plain values change as often as computation; byte for byte that is not Softland's own, since a plain value is a small thing. Shared, as far as six repositories can say: a small share of the definitions is data by its form.",
            "That tables change faster than computation is not shared once size is taken out. Part for part, three of the four others that have ten tables or more show it, and in the fourth no table changed. Byte for byte two show it and one shows the reverse.",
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
             "after": "ring's 14.7% is 2.9% without the version text of its project files, which the rule reads as a docstring."},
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
             "sub": "The repositories with ten tables or more. Part for part, and not byte for byte.",
             "rows": [
                 {"name": "clj-kondo", "small": "23 tables; two carry 21 of the 27 changes", "value": 3.22, "label": "3.2 times", "quiet": True},
                 {"name": "Softland", "small": "14 tables; two carry 36 of the 85", "value": 3.04, "label": "3.0 times"},
                 {"name": "penpot", "small": "467 tables", "value": 1.20, "label": "1.2 times", "quiet": True},
                 {"name": "sci", "small": "10 tables", "value": 1.19, "label": "1.2 times", "quiet": True},
                 {"name": "next-jdbc", "small": "12 tables, none changed in 37 commits", "value": 0, "label": "0", "quiet": True},
             ],
             "src": R + O_},
            {"type": "bars", "title": "The same ratio, byte for byte",
             "sub": "Counted after the report's second form, with no guess before it. A table is the larger thing in clj-kondo and Softland, and the smaller one in sci and penpot.",
             "rows": [
                 {"name": "sci", "small": "a table 426 bytes, a function 753", "value": 2.10, "label": "2.1 times", "quiet": True},
                 {"name": "penpot", "small": "628 against 726", "value": 1.38, "label": "1.4 times", "quiet": True},
                 {"name": "Softland", "small": "1,532 against 615", "value": 1.22, "label": "1.2 times"},
                 {"name": "clj-kondo", "small": "4,289 against 554", "value": 0.42, "label": "0.4 times", "quiet": True},
                 {"name": "next-jdbc", "small": "423 against 589; none changed", "value": 0, "label": "0", "quiet": True},
             ],
             "src": R + "other-repos/by_byte.py, from each repository's stock-bytes.edn and rows",
             "after": "The limits of both: six repositories, windows from seven weeks to two years, a rule that reads form and not meaning (it sees a little over half of sci's code), and no row checked by hand."},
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
            {"type": "table", "title": "What carries over to things that are not code",
             "sub": "A view of the session. Nothing that is not code was run, beyond markdown going in by its sections and coming back.",
             "head": [{"t": "what the night met with code"}, {"t": "for an outline, a paper, a graph of claims"}],
             "rows": [
                 ["a blank between two things is no thing; a header in a comment is one", "the same for the blank between two paragraphs, and for a heading"],
                 ["three rules of identity, and a matcher that guesses", "the same three, and worse: a paragraph has no name to match by. A thing that is born in the store never needs the matcher"],
                 ["order as a number failed with two writers", "every list, outline and document has an order. The store has no rule for it, and the first two people who write in one outline will meet what the two writers met"],
                 ["what points at what is as good as the tool", "for prose it is said by the writer (a link) or guessed"],
                 ["the way back out is required, and a build checks it", "needed only while another tool holds the truth. Nothing checks it as a build does"],
                 ["a part is coarser than a line", "for prose a paragraph is the natural part, and nothing finer exists to compare with"],
             ],
             "after": "The line on order is the most general thing the night found, and it is not about code: nothing lets a writer say “only if this place is still as I saw it” about a place that it does not hold yet."},
        ],
    })

    # ---------- what the store lacks ----------
    GATE, KIND, READ, TOOL = "a gate's rule", "a kind of value", "a read", "the writing tool's"
    blocks.append({
        "sheet": None,
        "title": "What the store does not have for this use",
        "prose": [
            "Each line was met in a run. None is a fault of the store against its own page; several are on that page already, under what cannot be got back and what is not decided. They are what this use asks of it.",
            "They are not all Sid's to decide. Five are rules of a gate and two are kinds of value: those are his. Six are reads, which a session may build. Two belong to the tool that writes code in.",
        ],
        "figures": [
            {"type": "table", "title": "Wanted, what the store has today, what it cost in the night, and whose it is",
             "head": [{"t": "", "num": True}, {"t": "what this use wanted"}, {"t": "what the store has today"}, {"t": "what it cost"}, {"t": "whose"}],
             "rows": [
                 [1, "a value that is bytes", "no value for bytes", "317 files, half of the repository's bytes, stayed outside", KIND],
                 [2, "write this unless the place holds something", "a fact that names nothing to replace becomes current", "67,858 reads before 25,386 facts; two parts with one order number; a covered fact lost with no word", GATE],
                 [3, "to replace or take away a fact of the base from a lane above", "a fact of the base can only be covered", "a careful writer in a fresh lane is no better protected than a careless one", GATE],
                 [4, "a check of what an act says it read", "what its maker says that it saw; no gate checks it. A place's answer does not carry it: a second read, of the act, gives it to whoever may read the act whole", "the one read that showed a clash showed it only because the builder's acts carried it; the command line's write puts none on an act", GATE],
                 [5, "the places that two lanes both hold", "a read for one place that the asker already knows", "a reader must know beforehand where to look", READ],
                 [6, "the tree as it was at a stamp", "the current fact at each place", "all 258 acts of a lane read, and the 70 accepted applied in order, for one past tree", READ],
                 [7, "a change of more than 256 facts taken whole", "an act is the unit taken whole", "40 to 46 of 97 commits were more than one act: a reader between two sees half a commit", GATE],
                 [8, "what nothing points at", "a read of what points at one thing", "1,043 reads and 18.4 s for the unused definitions of the store's tree, and the answer was wrong for 7 functions written with a declare", READ],
                 [9, "find by text, or by the start of a path", "reads by place, thing, range, and what points at a thing", "every find read all of the lanes: 16 reads, 28,239 places, 5.1 MB. The trial's agent read 83 MB over three tasks", READ],
                 [10, "a read that asks two keys at once", "one key for each read", "the part named so of this file cannot be asked", READ],
                 [11, "to find a lane again", "a read of one named lane", "a lane whose id the program lost was lost, twice in the night; each run was made again", READ],
                 [12, "an order for two parts with one order number", "no rule", "the file came out in two orders from two readers", TOOL],
                 [13, "a value for a regex", "none", "four values of the kept source are regexes", KIND],
                 [14, "to take a covering fact away, so the lane below shows again", "a retract, which holds the place as nothing here", "the file could not be made; the only way back is to write the lower lane's text again", GATE],
                 [15, "a file's mode", "nothing: the session's program wrote no fact for it", "git's 13 symbolic links come out as plain files, and 22 files would lose their executable bit", TOOL],
             ],
             "src": "the report, with the store's own words and the run for each line",
             "after": "A gate's rule changes what a gate accepts or what a table holds, and a kind of value is the form of a stored record: both are Sid's. Where a read needs a new table, that table's form is the store's design. The writing tool's two are choices of the session's program: another cut could do otherwise on the store as it is. Lines 2 to 7 are one thing seen from several sides: the store's unit of care is a place in one lane, guarded only when the writer names what it read."},
        ],
    })

    # ---------- the guesses ----------
    G = lambda n, g, ran, c: [n, g, ran, c]
    blocks.append({
        "sheet": None,
        "title": "The session's guesses, each written before its run",
        "prose": [
            "Twenty-one guesses. An outside view pointed out that several could not fail, so those are marked: they follow from how the store or git is specified and say nothing about anyone's judgment.",
            "Over the ones that could fail, the session was right about how much of the code is data by its form, how far the tools reach and the size of the diff, and wrong about almost every cost: facts for a commit, which rule of identity is cheapest, how much of a file a commit touches, what keeping the prose apart saves, how often plain values change, and how much slower an agent is with the store alone.",
        ],
        "figures": [
            {"type": "table", "title": "Guess, what ran, and whether it held",
             "head": [{"t": "", "num": True}, {"t": "the guess, short"}, {"t": "what ran"}, {"t": ""}],
             "rows": [
                 G(1, "at least 99% of text files come back from parts; at most five forms over the limit", "3,551 of 3,551; two parts over, both data", chip("held-yes", "held", "the first half could not fail")),
                 G(2, "at least 98% of Clojure files are cut by the parser", "809 of 814", chip("held-yes", "held")),
                 G(3, "the median commit writes 30 facts or fewer; a move costs the name rule over 20 times", "99 and 148 facts; 18.5 times", chip("held-no", "not held")),
                 G(4, "the tree from the store passes the same proofs; a turn under 15 s, over 80% of it JVM and proof", "the same counts in five proofs; turns of 18.2, 14.3 and 18.9 s at a load of 26, 45 to 72% of them JVM and proof", chip("held-partly", "partly", "the proofs could not fail; the time did not hold under load")),
                 G(5, "10 to 20% of definitions are values and tables; computation over 85% of the bytes", "10.3%; 76.5% of the bytes", chip("held-partly", "partly", "the first at the edge; the second not")),
                 G(6, "60% or more of the uses point outside", "59.0% from all of the kept trees; 79.2% from the kept source alone", chip("held-partly", "at the line")),
                 G(7, "70% or more of the program's lines know no format", "77.6%, by the session's own sorting", chip("held-yes", "held", "weakly")),
                 G(8, "the id as content: past trees by reads alone; 1.5 to 3 times the facts", "yes; half as many facts", chip("held-partly", "partly", "the first half could not fail")),
                 G(9, "the second turn: a runtime made from the tree out of the store takes the code in and gives it back", "three times yes: it started, took 112 acts, gave git's ids back", chip("held-construction", "could hardly fail", "the first tree was already git's")),
                 G(10, "the six two-writer cases, cell by cell", "every cell as guessed", chip("held-construction", "could not fail")),
                 G(11, "tables change at least twice as often as computation; values less often", "3.0 times part for part (1.2 byte for byte); values equal", chip("held-partly", "partly")),
                 G(12, "at least 30% of the changes to computation are prose only", "55.4%; 31.8% without the three largest commits", chip("held-yes", "held")),
                 G(13, "the trial: both agents finish; the store's agent takes at least twice the time; fewer bytes read on two tasks, more on one", "both finished all three; 1,971 s against 2,005 s, task by task 1.4, 0.9 and 0.5 times, under unequal conditions; more characters on the first task, fewer on the other two", chip("held-partly", "partly", "held; not held; held")),
                 G(14, "a median commit's changed parts are under 15% of its files' bytes", "37.5%", chip("held-no", "not held")),
                 G(15, "the diff 1.5 to 2.5 MB; whole files 5 to 9 times; parts 2 to 4 times; prose apart 55 to 75% of parts", "1.6 MB; 8.2; 3.5; 86%", chip("held-partly", "partly", "the diff held and the two ratios follow from it; the last did not")),
                 G(16, "other repositories: values and tables 5 to 15%; tables one to two times computation; prose only under 15%", "three of six; two of the four with ten tables or more; six of six", chip("held-partly", "partly")),
                 G(17, "git with a file for each part stops in case 2 alone", "as guessed", chip("held-construction", "could not fail")),
                 G(18, "own merges: different files in at least 70%", "2 of 3 merges", chip("held-no", "not held", "three merges are no rate")),
                 G(19, "a second rater agrees on at least 90 of 100", "100 of 100", chip("held-yes", "held")),
                 G(20, "the matcher is right in 98, 95, 80 of 100 by rung", "50 of 50; 46 of 50; and 42 of 50 were gaps", chip("held-partly", "partly", "for gaps the question has no sense")),
                 G(21, "what a change to declared data is made of: plain values and plain rows at least half; code in a changed row 30 to 40%; fields or kind at most 15%; of the tables, code in a changed row at least 60%", "78 of 140; 39 of 140 (28%); 6 of 140; 38 of 64 (59%)", chip("held-partly", "partly", "held; just under; held; just under")),
             ],
             "src": "LOG.md (each guess at its time) and the report's table"},
        ],
    })

    # ---------- research ----------
    blocks.append({
        "sheet": None,
        "title": "What research could come of it",
        "prose": [
            "The test the session used: a sentence that could have turned out false, a way of checking it that someone else can repeat, and people outside the project who did not already know the answer. From tonight's runs as they are, none. The claims that held could not have failed. The numbers that could have are from one repository, or from a first count over six others in which no row was checked by hand. And nobody read a paper in full.",
            "The examiner, asked to break this judgment too, found it right, “and not too modest”, and found two places in the first draft that were still too proud. Both are changed.",
        ],
        "figures": [
            {"type": "table", "title": "Six kinds of thing, and the session's view of each",
             "sub": "A view of the session, not a run.",
             "head": [{"t": "what"}, {"t": "the view"}, {"t": "what it would take"}],
             "rows": [
                 ["knowledge for building Softland", chip("held-yes", "yes, now", "the real yield"), "nothing more: what the store lacks, sorted by whose each is; the order of a kept run against the gate rules; the blank gap; the grain; that declared data changes by rows; who may change which of the code's data"],
                 ["a measurement: where do changes go, and what are they made of", chip("held-partly", "perhaps"), "git alone, days. What is left of the first draft's sentence is weak: with size taken out the tables' factor has no shared direction, the prose is Softland's own, and the count of rows is 140 changes in one repository. Worth a week only if a reading of the field that mines repositories finds the count missing"],
                 ["a controlled comparison: what a write is checked against", chip("held-partly", "a proposal, not yet a test", "the outside view's"), "it has no sentence yet that could turn out false. Six to ten weeks of building, and paid runs that the outside view put at “a few thousand to low tens of thousands of dollars”. Tonight's one merge speaks against a large effect: a check by file would stop 9, by part 7, and git's lines stopped 2. Spending is Sid's alone, and the session does not ask for it"],
                 ["an essay on a system that holds its own source", chip("held-no", "not yet"), "two or three months of the store as the place of truth for real work. Tonight one agent worked in it for half an hour"],
                 ["a benchmark", chip("held-no", "no"), ""],
                 ["the way of working: a guess before each run, an outside view that sorts what could fail, an examiner set on the report", chip("held-partly", "keep as practice"), "the examiner found sixteen things after the session's own review had passed the report. One night is no evidence for a method"],
             ],
             "src": "the report, " + R + "related-work/VIEW.md and " + R + "examiner/FINDINGS.md"},
            {"type": "list", "title": "Six lines that would make the next sheet an experiment",
             "sub": "This sheet asks what it would look like, and the honest form of an answer to that is a description. For a verdict a sheet needs these from Sid, written before the run.",
             "items": [
                 "one sentence that he believes and that could turn out false;",
                 "what he would do differently if it did;",
                 "against what it is compared: files, git, another design of the store;",
                 "his own guess of the number;",
                 "how many cases: one of anything gives no rate (tonight: one merge, one run of each agent, one repository);",
                 "who checks the result, other than whoever built it.",
             ]},
            {"type": "table", "title": "Four sentences drafted from the sheet's whys, to pick from, change or throw out",
             "sub": "Each could turn out false. The numbers in them are the session's guesses, not findings.",
             "head": [{"t": "the sentence"}, {"t": "against"}, {"t": "tonight"}],
             "rows": [
                 ["An agent with the store alone finishes small changes to Softland's code as often as an agent with files, in at most one and a half times the time.", "files; twenty tasks, three runs each, both agents under one load, with checks that neither wrote", "3 of 3 for both; 1.4, 0.9 and 0.5 times, under unequal conditions"],
                 ["Of the changes made in a month to the things I would call understood (Sid lists them first), at least 80% are a row added, removed or changed, with plain data in it.", "the same count for functions", "78 of 140, by the session's rule of form and not by his list"],
                 ["With a process that stays up and takes a changed part from a watch, a change to one definition is checked in under 2 seconds, nine times in ten.", "tonight's 14 to 19 s, with the files made and a JVM started each time", "not built"],
                 ["When two agents change one code base at once, a check by part of what each read stops at most half of the pairs that a check by file stops, and lets through no broken build that the file check would have stopped.", "the file", "one merge: 7 of 9 would still stop, so the session's guess is that this sentence is false as written"],
             ]},
        ],
    })

    # ---------- whose to decide ----------
    blocks.append({
        "sheet": None,
        "title": "What is whose to decide",
        "prose": [
            "The report ends on this, with the grounds for each line and the hostile case that the examiner put to it. Nothing here was built or written into a page of decisions. The lines are sorted by whose each is: Sid's (a rule of the store, a form that is kept for good, spending), and theirs: whoever writes code into a lane, with a default that Softland owes them as data they can change.",
        ],
        "figures": [
            {"type": "table", "title": "Sid's, with the session's position for him to turn",
             "head": [{"t": "", "num": True}, {"t": "what"}, {"t": "the session's position"}],
             "rows": [
                 [1, "an order of three things: a kept run of this study, the gate rules that this study asks for, and the rules' edition", "the way to mark the rules' edition first; then the gate rules; then this study's log, kept. By a session's pick of 2 December, his to turn, no gate rule changes after the first kept act until the rules' edition can be marked. A study that asks for changes to the gates is a poor first kept act"],
                 [2, "the names and shapes of the facts, from the moment they would be kept", "no kept run writes them bare. They take a prefix that says they are this experiment's, and order as a number goes in as this experiment's shape and not as the order"],
                 [3, "two writers of one thing", "his direction of 27 November: such cases “should be raiesed and decisions lay on that group or lane”. How both are kept is not designed: C3 on the open page. The first step is in Softland's own tools: a writer says what it read"],
                 [4, "a read as of a stamp", "put off on 14 October: “time travel will do later”. When it comes: a stamp for each lane, since lanes have no order among each other; and a group of acts taken whole, since a stamp inside a commit of several acts gives a tree that never was"],
                 [5, "the floor's own tables, made from facts", "possible at build, and not where to start. Start with one default of one tool that those who use Softland would choose, kept as facts and read at run: how the command line reads a bare word"],
                 [6, "a module beside the store that makes facts from the log", "his, since it changes what stands beside the store. For Softland's own code, not before the store is the place of truth for code"],
                 [7, "spending on a comparison", "the session does not ask for it"],
             ],
             "src": "the report, “What is yours to decide”"},
            {"type": "table", "title": "Theirs, with the default that the session would give Softland's own lanes",
             "sub": "Not rules of a gate: the store took every one of them tonight unchanged.",
             "head": [{"t": "", "num": True}, {"t": "what"}, {"t": "the session's position for the default"}],
             "rows": [
                 [1, "what makes a piece of code the same thing tomorrow", "a setting of the lane, shared by its writers and readers. Where the store is the truth: an id of its own, given at birth. While git is the truth, which is today: the id from the name. For code that never changes once written: the id as content"],
                 [2, "whether the docstring has a place of its own", "no split at write: a reader with a parser draws it. A builder told a change of prose from a change of code for all 2,799 changes, from the two texts alone"],
                 [3, "where the facts live that can be computed: the uses, code made from a model, a proof's result", "a range. The reader computes at read; or a tool writes them as facts and says what each was made from; or a module beside the store makes them from the log, which is Sid's. For Softland's own code the first, for now. The second is a cache by the project's own word, to be examined by a new session before anyone builds on it; and never facts with no word on what they were made from"],
                 [4, "a blank between two things, and a header", "a blank gap gets no thing. A header in a comment is the cut's choice: a thing, or it hangs on the form after it"],
             ],
             "src": "the report, “Theirs, with a default that Softland owes them”"},
            {"type": "list", "title": "Decided already",
             "sub": "Named so that nothing above reads as a new question.",
             "items": [
                 "An experiment's log is kept for good (2 December).",
                 "“time travel will do later” (14 October).",
                 "“What one gate puts in order is a lane”; “layer” stays Sid's word, for a group of acts of any size (25 and 27 November).",
                 "Each lane holds a copy of each grammar that it uses, and a gate reads it on its own task (7 October). Not built.",
                 "Two writers of one thing are raised, and the group or lane decides, with a default (27 November). Not designed.",
             ],
             "src": "src-store/README.md, the Decisions sections; the permissions page, question 10"},
        ],
    })

    return {
        "meta": {
            "kicker": "Experiment Sheet 1 · run 5 to 6 December 2026 · subject: commit 26937a0e",
            "lede": [
                "Softland's own code was put into Softland's store, read, changed, brought back out and built, in a store that ended with the night's container. This page shows what that looked like and what was counted. The report beside it says what the session makes of it.",
                "Both are in their second form. An examiner was set on the first and found sixteen things wrong or said too strongly; the notebook goes through them one by one. The examiner has not read this form.",
            ],
            "footer": "Every number is from a run of the night and names its file under src/proposal/code-in-softland-2026-12-05/. One repository, one machine, one run of each thing unless said. Views are marked as views.",
        },
        "sheet": {"look": "Curious what it would look like"},
        "findings": [
            {"t": "The code sits in the store as text and comes back as the same files.",
             "d": "3,551 text files went in as 59,752 parts and came back with git's id for each. The tree from the store built and passed the store's proofs. What was never written did not come back: a file's mode.",
             "how": "Ran. It could hardly have failed: a cut that tiles a text gives the text back."},
            {"t": "Half of the changes to a function here are changes of its words.",
             "d": "Over 96 commits, 57% of the changed parts changed in the docstring alone. Docstrings are 35% of the source's bytes.",
             "how": "Ran. Softland's own habit: under 15% in six other repositories."},
            {"t": "The tables that hold code change three times as often as computation, part for part.",
             "d": "14 of 1,160 definitions, changed mostly as code. Most of the factor is size: byte for byte it is 1.2, and 2 for changes of code. Two of the fourteen carry 36 of the 85 changes.",
             "how": "Ran. Among four other repositories with ten tables or more: part for part the same direction in three; byte for byte in two, and the reverse in one."},
            {"t": "What is done to the code's declared data is done to its rows.",
             "d": "Of 140 changes of code to the definitions that are data by their form, 129 added, removed or changed rows. In the plain values the rows are plain (65 of 75). In the tables they hold code or a function's name (54 of 64).",
             "how": "Ran, with a guess written before it. One repository, and 121 of the 140 are to twenty definitions."},
            {"t": "A part is finer than a file and coarser than a line.",
             "d": "In the one real merge where both sides changed the same files (9 files), both changed the same part in 7. Git stopped in 2 and merged 5 with no word.",
             "how": "Ran, on one merge."},
            {"t": "In a lane that two writers share and that already holds the place, the careless writer wins.",
             "d": "A write that names nothing it replaces becomes current. Sent last, it covers the careful writer's text. Sent first, it makes the careful writer, who named the fact that it read, the one refused.",
             "how": "Ran once each. It follows from the store's own model page."},
            {"t": "An agent with the store alone, and no file, finished the same three small changes as an agent with files.",
             "d": "All six passed the same whole check. By the clock, 33 minutes each for the three; task by task the store's agent took 1.4, 0.9 and 0.5 times the file agent's time.",
             "how": "Ran once each, under conditions that were not equal. It says that it can be done, and nothing about which is faster."},
            {"t": "The store lacks fifteen things for this use.",
             "d": "A write that holds only if the place is empty, a read as of a stamp, a way to take a covering fact away, a find by text, and more. Each was met in a run. Seven are Sid's to decide; six are reads; two are the writing tool's.",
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

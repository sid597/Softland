"""The page's evidence: its typed figures, and the passages that were checked
against the runs' files. Every number is copied from a run's RESULT file,
named in the figure's `src`. Edit here, then run build.py.

How the page is arranged is not said here. `frame.py` takes each block's
figures and passages from this file and sets them under the line of Sid's
sheet that they answer. A block's `prose` is first what was run, then what
came back, in words.

Third form, after the examiner's second read (LOG.md, "The examiner's second
read, and what was done about each"): the count against functions of the same
size in place of the recount by byte, the slow proof and which commits reach
it, the trial's clocks and what it broke, and each number or claim that the
second read's findings changed."""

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
             "src": R + "pass-a/RESULT.md, " + R + "pass-b/RESULT.md, " + R + "cutter/RESULT.md; the modes from git's own list at the subject commit"},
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
            "How much the store knows about code is a scale, and each step up needs something that knows the language. Text and parts ask nothing about meaning and are complete. Names and uses are as good as the tool that knows the language: tonight the uses were wrong for 7 functions written with a declare. A declared model is design work, case by case.",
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
            "A tenth of the definitions is data by its form, and over the 96 commits that change this source it takes a tenth of the changes. Part for part the tables that hold code are changed three times as often as computation, and mostly as code. A table is the larger and the older thing, and larger and older parts are changed more. Held against functions of its own size, for the time that each part was alive, a table is changed 1.5 times as often, and 2 times for changes of code.",
            "A count that was added after the examiner's first read, with a guess written before it, sorted the 140 changes of code to these definitions by what changed. One of its numbers was open: of the 64 changes to the tables, 54 are to rows that hold code or name a function, and 8 to rows of plain data. That 129 of the 140 changed rows follows from the count's own rule, and that the plain values' rows are plain follows from what a plain value is.",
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
            {"type": "table", "title": "The parts changed most often",
             "head": [{"t": "part"}, {"t": "what it is"}, {"t": "changes", "num": True}, {"t": "as code", "num": True}],
             "rows": [
                 ["the ns form of softland.store.act", "wiring and the namespace's docstring", 26, 1],
                 ["the ns form of record.rows", "wiring and the namespace's docstring", 21, 3],
                 ["act/shapes", "a table: the act's shape, declared as data", 18, 16],
                 ["declaration/rule-checks", "a table: each rule and its check", 18, 13],
             ],
             "src": R + "change-rate/RESULT.md",
             "after": "declaration/store-keys, a plain map of the store's own keys, has 16 (10 as code), in sixth place with two others."},
            {"type": "bars", "title": "How many times as often a table is changed as computation, by what it is held against",
             "sub": "1 would be equal. Each bar takes one more thing out of the factor.",
             "rows": [
                 {"name": "part for part", "small": "the parts that stand at the subject", "value": 3.04, "label": "3.0 times", "quiet": True},
                 {"name": "for each commit that a part was alive", "small": "a table is the older thing: 31 days against 20", "value": 2.21, "label": "2.2 times", "quiet": True},
                 {"name": "against functions of its own size", "small": "the parts at the subject, in six bands of bytes", "value": 1.81, "label": "1.8 times", "quiet": True},
                 {"name": "both: its own size, each commit alive", "small": "for changes of code alone: 2.0 to 2.1", "value": 1.47, "label": "1.5 times"},
             ],
             "src": R + "change-rate/by-age.txt and by-size.txt (by_age.py and by_size.py), from builder 4's rows and git's list of moved files",
             "after": "The second form divided each class's changes by the bytes that the class holds, got 1.2, and called that size taken out. The examiner's second read showed that it is not; the next figure shows why. The last two bars were counted after the examiner's own numbers were known (2.0 to 2.2 on the parts at the subject, by a join on names), so they are a check of those and no guess. They rest on 14 tables and 85 changes, and two tables, act/shapes and rule-checks, carry 36 of them. A part's age itself shows nothing: the 96 commits come in two bursts a month apart, and a function in its first week is changed as often as one past its 30th day. Plain values against functions of their size: 1.2. All data by form together is 9.7% of the forms and takes 10.6% of the changes, or 11.4% when parts added and removed are counted too; computation takes 74% and 78%."},
            {"type": "bars", "title": "Of each 100 functions alive when a commit arrives, how many it changes, by the function's size",
             "sub": "Each part, at each commit that it was alive for, in the band of its bytes at that time.",
             "rows": [
                 {"name": "under 200 bytes", "small": "13,249 part-commits, 205 changes", "value": 1.5, "label": "1.5"},
                 {"name": "200 to 500", "small": "15,498 part-commits, 487 changes", "value": 3.1, "label": "3.1"},
                 {"name": "500 to 1,000", "small": "12,356 part-commits, 551 changes", "value": 4.5, "label": "4.5"},
                 {"name": "1,000 to 2,000", "small": "7,978 part-commits, 475 changes", "value": 6.0, "label": "6.0"},
                 {"name": "2,000 to 4,000", "small": "2,661 part-commits, 245 changes", "value": 9.2, "label": "9.2"},
                 {"name": "over 4,000", "small": "925 part-commits, 116 changes", "value": 12.5, "label": "12.5"},
             ],
             "src": R + "change-rate/by-size.txt (by_size.py)",
             "after": "Over twenty times the bytes give eight times the changes. So changes for each 1,000 bytes fall as a part grows, and a division by bytes makes any class of large parts look quiet: it takes no size out. A table is 1,532 bytes on average against a function's 615. Tables in the same six bands: 2.5, 4.1, 8.5, 5.1, 17.2 and 18.3, from 3, 8, 9, 13, 39 and 13 changes. Held band by band against these bars, the tables' 85 changes are 1.47 times what functions of those sizes had, and a second cut into bands gives the same."},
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
             "after": "One more of the 140 is to a computed value. Over all 140: plain rows 73, a function's name 17, code 39, one plain value 5, the rows' fields 5, the kind of the whole 1. What the count could and could not have shown: a row is a top-level entry, and whatever changes inside one, at any depth, makes it a changed row, so that 129 of the 140 are changes of rows follows from the rule; and a plain value has no symbol and no call, so its changed rows are plain. Open was the tables' bar alone. The rows' fields, 5, is a floor: the program sees a change of fields only when the set of key names over all rows changes. The examiner opened two commits that it missed: one changed every argument in 11 rows of the command line's table from a string to a call, and one put a flag on ten rows at once. Of the 129, 70 touch more than one row. The builder read twelve by hand and agreed with all twelve; a key that is renamed counts as a row removed and a row added. 121 of the 140 are to twenty definitions, in one repository."},
            {"type": "table", "wide": True, "title": "Three cases: the store holds the fact, and the code is made from it",
             "sub": "The facts sit in a lane of their own. A maker, written for each case, reads them and writes the definition's text.",
             "head": [{"t": "case"}, {"t": "facts", "num": True}, {"t": "the made text"}, {"t": "a change, as facts"}, {"t": "what then happened"}],
             "rows": [
                 ["the six limits", 23, chip("held-yes", "the same bytes"), "max-facts to 300: one fact", "6 of 754 checks fail, the same six as when the text was changed"],
                 ["the store's keys", 43, chip("held-yes", "the same bytes"), "one key's “written again” to false: one fact", "2 of 754 fail: who may write a setting had changed"],
                 ["the command line's commands", 185, chip("held-partly", "the same forms", "6,100 bytes against 6,188: a line break is no fact"), "a new command: 7 facts", "it ran from the tree out of the store"],
             ],
             "src": R + "pass-e/RESULT.md, part 2",
             "after": "What stayed code in the maker: the form of a definition, the order and padding inside a map, and every piece of code inside a table. And one fact changed what the gate does: such a fact is not a description."},
        ],
        "closing": [
            "The sheet's line begins “smth I understand”, and the session's rule was about brackets. The count of rows measures the syntax of changes to written-out data, and of its numbers only the tables' was open: what is in a changed row of a table is a function or its name 54 of 64 times, so a record for such a row holds code as text, or points at code. Plain rows are not enough either. In the second of the three cases, one plain fact of the store's keys changed who may write a setting. Whether a thing can be created, read, updated and deleted as records turns on whether whoever changes a row can foresee what the change does, and that lies in the meaning and not in the form.",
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
            "Measured late, on a quiet machine: a turn is five seconds, and half of it is bringing the tree out of the store. And one of the store's proofs takes four and a half minutes, which is nearly all of any whole check; half of the commits change no code in a file that it loads. The examiner saw neither.",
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
            {"type": "bars", "title": "Where the time of a turn goes, on a quiet machine",
             "sub": "A turn is an act, the tree out and one proof. Three turns with nothing else on the machine; the builder's own work raised the load to 1.6 to 3.1 on four cores. Bars at the middle of each range.",
             "rows": [
                 {"name": "the whole tree out", "small": "16 reads, 28,239 places", "value": 2.68, "label": "2.5 to 2.9 s"},
                 {"name": "the smallest proof", "small": "a fresh JVM each time", "value": 2.45, "label": "2.3 to 2.6 s"},
                 {"name": "one file out", "small": "81 reads: one for each part", "value": 0.76, "label": "0.6 to 0.9 s"},
                 {"name": "the act", "small": "the change itself", "value": 0.023, "label": "22 to 24 ms"},
             ],
             "src": R + D_ + ", section 6b, and quiet.edn",
             "after": "A turn took 4.9 to 5.4 s. The act is under 1% of it, the proof and its JVM 44 to 49%, and the rest is bringing the tree out of the store, which files do not cost. The first set, taken with the machine's load at 26, gave 18.2, 14.3 and 18.9 s: most of that was the load. The proof in these turns is the smallest of the store's and cannot see the change. The one that can took 5.7 to 7.6 s in a JVM of its own. In a JVM that stays up, loading the changed namespace again took 0.04 s and the proof's checks 2.7 s, and they saw the change. That was measured once; nothing was kept up after it."},
            {"type": "bars", "title": "The store's four pure proofs, each alone on the quiet machine",
             "sub": "Seconds, each in a JVM of its own. The trial's whole check runs all four.",
             "rows": [
                 {"name": "the read path's pure proof", "small": "297 checks in 22 tests", "value": 272.7, "label": "272.7 s"},
                 {"name": "the pure proof", "small": "754 checks", "value": 5.7, "label": "5.7 s", "quiet": True},
                 {"name": "the permission proof", "small": "75 checks", "value": 2.2, "label": "2.2 s", "quiet": True},
                 {"name": "the act's proof", "small": "125 checks", "value": 1.6, "label": "1.6 s", "quiet": True},
             ],
             "src": R + D_ + ", section 6b, and quiet.edn",
             "after": "The other three take ten seconds together. Pass D's result page had said of the read path's proof “tens of seconds on a quiet machine”; nobody had run it on one, and it was wrong."},
            {"type": "bars", "title": "Where the read path's proof spends its time, test by test",
             "sub": "Seconds, in one JVM, the clock read around each of its 22 tests. 258 s in all.",
             "rows": [
                 {"name": "the review's probe of the read path, written again", "small": "5 checks", "value": 122.7, "label": "122.7 s"},
                 {"name": "an asker whose own permission does not stand is told nothing", "small": "3 checks", "value": 64.1, "label": "64.1 s"},
                 {"name": "every order of the callbacks", "small": "67 checks", "value": 59.5, "label": "59.5 s"},
                 {"name": "a row above hers is read after her own", "small": "4 checks", "value": 8.7, "label": "8.7 s", "quiet": True},
                 {"name": "the other 18 tests", "small": "218 checks", "value": 1.1, "label": "1.1 s", "quiet": True},
                 {"name": "starting the JVM and loading the proof", "value": 1.9, "label": "1.9 s", "quiet": True},
             ],
             "src": R + "pass-d/slow-proof-times.txt, from slow-proof-each-test.clj beside it",
             "after": "Three tests take 246 of the 258 s. Each of the three walks every order of the moves of a small world and holds each end against what a read asked once gives, and holds nothing back: the proof is slow because it is exhaustive, not because anything in it waits. That its time is the number of worlds was first only read from its text; the next two figures measure it. Every second here is this container's. The proof is Sid's and was not touched."},
            {"type": "bars", "wide": True, "title": "The same proof as it stood at earlier commits",
             "sub": "Seconds for the whole command, each from a tree of that commit, alone on the quiet machine in this container. The page of the proofs has said “a few seconds” since 12 October.",
             "rows": [
                 {"name": "12 October", "small": "9541425 · 12 tests, 152 checks", "value": 9, "label": "9 s", "quiet": True},
                 {"name": "16 October", "small": "3a41c91 · 12 tests, 213 checks", "value": 12, "label": "12 s", "quiet": True},
                 {"name": "21 November", "small": "34fdab0 · 12 tests, 223 checks", "value": 12, "label": "12 s", "quiet": True},
                 {"name": "22 November", "small": "27d883a · 16 tests, 241 checks", "value": 31, "label": "31 s", "quiet": True},
                 {"name": "25 November", "small": "9d08cf5 · 21 tests, 277 checks", "value": 84, "label": "84 s", "quiet": True},
                 {"name": "27 November", "small": "ca33cd0 · 21 tests, 277 checks", "value": 87, "label": "87 s", "quiet": True},
                 {"name": "28 November, 03:54", "small": "e7f1f6c · 21 tests, 283 checks", "value": 317, "label": "317 s"},
                 {"name": "28 November, 11:07", "small": "d1e9087 · 21 tests, 283 checks", "value": 323, "label": "323 s"},
                 {"name": "28 November, 13:17", "small": "ea6cbb0 · 21 tests, 289 checks", "value": 315, "label": "315 s"},
                 {"name": "2 December", "small": "e6f756a · 22 tests, 299 checks", "value": 314, "label": "314 s"},
                 {"name": "3 December, the subject", "small": "26937a0 · 22 tests, 297 checks", "value": 252, "label": "252 s"},
             ],
             "src": R + "pass-d/slow-proof-history.txt, from slow_proof_history.py and history/ beside it",
             "after": "It took 9 s on 12 October, when a review set the page's sentence from its own runs of 4 s (this container is about twice as slow as that machine was). It took 87 s at a commit of the evening of 27 November and 317 s at one of the night that followed, and of the 24 commits from the first to the second, the second is the only one that changes the proof. At the commit between them that brought the rights query into the source the proof does not load: its helper names a function that the source no longer has. By git that holds for about four hours of that night's commits, and the commit that mends it is the one in which the proof became nearly four times as slow. No check failed at any of the eleven that ran. Nothing told anyone: no line of the page changed, and no check holds a time or a number of worlds. Every second is this container's; what the proof takes on Sid's machine is not known."},
            {"type": "table", "wide": True, "title": "The worlds that its plays met, by the proof's own count",
             "sub": "Before: the commit of 27 November, 20:16. After: the commit of 28 November, 03:54. Worlds are summed from the lines that the proof prints.",
             "head": [{"t": "test"}, {"t": "checks", "num": True}, {"t": "before: worlds", "num": True}, {"t": "seconds", "num": True},
                      {"t": "after: worlds", "num": True}, {"t": "seconds", "num": True}, {"t": "more worlds", "num": True},
                      {"t": "the subject: worlds", "num": True}, {"t": "seconds", "num": True}],
             "rows": [
                 ["every order of the callbacks", "67", "86,601", "9.9 s", "448,200", "59.1 s", "5.2 times", "447,661", "60.1 s"],
                 ["the review's probe of the read path, written again", "5", "39,172", "25.8 s", "188,719", "134.5 s", "4.8 times", "202,114", "119.8 s"],
                 ["an asker whose own permission does not stand is told nothing", "3", "17,905", "12.4 s", "225,135", "97.6 s", "12.6 times", "164,628", "60.4 s"],
             ],
             "src": R + "pass-d/slow-proof-history.txt; the proof's own lines are in history/ beside it",
             "after": "With the same checks the worlds multiplied 5.2, 4.8 and 12.6 times, and a world costs about what it did: 0.1 ms in the first test, 0.4 to 0.7 ms in the other two. So the time is the number of worlds. Read, why: in that night's commits a read's rights in a lane became a query of their own, which can be in flight while everything else goes on, and in the second of these two commits the proof's player got two more kinds of move for it, the query served and its answer arrived. Every order of those among the other moves is a world."},
            {"type": "bars", "title": "Where that proof's time goes, by the JVM's own sampler",
             "sub": "Share of 16,883 samples of the thread that runs the tests, in one more run at the subject. Cut by where the proof calls into the store's source.",
             "rows": [
                 {"name": "the store's reading", "small": "“What a read wants now”, worked out again in each step", "value": 40.5, "label": "40.5%"},
                 {"name": "the store's other functions", "small": "which sources to join or leave, the answer, the rights", "value": 18.1, "label": "18.1%"},
                 {"name": "the proof's own code", "small": "its player and its tables", "value": 30.1, "label": "30.1%", "quiet": True},
                 {"name": "the store's order of keys, called by the proof", "small": "to find a world in its set of worlds seen", "value": 11.1, "label": "11.1%", "quiet": True},
             ],
             "src": R + "pass-d/slow-proof-profile.txt, from slow_proof_profile.py beside it",
             "after": "Three fifths of the time is the store's read path being run, and two fifths the proof's own bookkeeping. The player was making the next world in 73% of the samples and looking a world up in its set of worlds seen in 21%. The session had guessed that the store's share would be the code that works out rights; that is 5% of the store's samples by the innermost frame, and 39% counted as widely as it can be. What this says of a live read in the product is not known: a world of the proof has a handful of rows. One run. The settings ask for a sample every 10 ms and the run gave one for each 16 ms; the collector's pauses are not the reason (2.9 s in all), and the shares take the missing ticks to be like the others. The counting program's first output read five frames of each stack and was thrown away before anything was written from it."},

            {"type": "table", "title": "Which changes can reach that proof",
             "sub": "A proof can be moved by a change only in a file that it loads, and what it loads is its requires and theirs.",
             "head": [{"t": "what"}, {"t": "how many", "num": True}],
             "rows": [
                 ["source files of the kept trees that the read path's proof loads", "13 of 48"],
                 ["that the four pure proofs load together", "21 of 48"],
                 ["commits that change code in a file that it loads", "47 of 96"],
                 ["the same, since the proof was added on 12 October", "32 of 76"],
                 ["the trial's first task: changed source files that it loads", "2 of 2"],
                 ["the second task", "0 of 1"],
                 ["the third task", "0 of 2"],
             ],
             "src": R + "relations/reach.txt (reach.py), from the kept require edges, builder 4's rows and git",
             "after": "All 13 are the store's. For the other half of the commits its four and a half minutes buy nothing, and in the trial's second and third tasks the session's own check made both agents wait on a proof that the change could not have moved. The count holds old commits against what the proof loads today. It needs no store: what a proof loads is in the ns forms of the files."},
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
             "head": [{"t": "the watch"}, {"t": "the two changes arrived after", "num": True}],
             "rows": [
                 ["on one place", "250 and 260 ms"],
                 ["on the whole lane", "230 and 260 ms"],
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
            "The same three tasks in the same words, one run each. The store's agent had no file of the code. It had a command line over the store, made by a builder that evening: find the parts whose text matches, read a part, write a part, bring the tree out, check it. A script over its transcript found that it opened no file of the code; neither the transcript nor what the script printed is kept.",
            "All six trees passed the trial's whole check: a check for the task and the store's four pure proofs. That check is the session's, and it sees the kept trees and nothing outside them. In the third task the store's agent left a fault that the check cannot see, and that no run shows today. On time the run says nothing: the conditions were not equal, by the session's own faults, and the two clocks do not end at the same thing. What both waited on longest was the whole check, and nearly all of that is one proof.",
        ],
        "figures": [
            {"type": "table", "title": "Three tasks, both agents",
             "sub": "The tasks: the most facts that one act may hold goes from 256 to 300; the command line gets a new command, whoami; the function next-stamp is renamed. Seconds run from a task's start to its end; “in the check” is the part of them inside the whole check or waiting for it; characters are what the tools gave the agent; files changed are the files that differ from the start. No bars are drawn for the times: the conditions were not equal, and a picture would invite the comparison.",
             "head": TASKS,
             "rows": [
                 ["passed the trial's whole check", "both", "both", "both"],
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
             "after": "The two clocks do not end at the same thing. From its first start to its own last end the file agent took 2,005 s and the store's agent 1,971 s. But the file agent's whole check for its first task was asked in that last second, waited 318 s behind the other agent's, and passed 2,619 s after its start; the store's agent's last whole check passed 1,969 s after its start. Nor are the spans alike task by task. The store's agent's 1,000 s for the first task hold 465 s of whole check and waiting, and the file agent's 695 s hold none: the session's wrapper was broken, and it ran the four proofs itself, twice. The file agent's 653 s for the second count from its second start and leave out 183 s of its first, and for the last 315 s of its 788 s on the third it was back on the second; its tool calls and characters for those two tasks are not clean for the same reason. The second form gave “33 minutes each” and three ratios from these spans. They compare unlike things and are gone. In whole checks: 650 of the file agent's 2,005 s, and 909 of the store's agent's 1,971 s, or 1,202 with its waiting behind the other's checks."},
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
             "after": "Over the three tasks: 105 calls, 83 MB read from the store and 252 KB written to it, since each write sends a whole part, to change a few kilobytes; 55 facts in 40 acts, none refused. Each find by text read the whole lane, since the store has no read by text. The rename kept the function's id. Its 14 facts are its text, its name, the text of each part that used the old name, and 4 that a fault of the bench wrote; 10 of the first task's 37 are of that fault too."},
            {"type": "list", "title": "What was not equal",
             "sub": "So the times are no comparison of two ways of working.",
             "items": [
                 "The session's wrapper for the checks did not parse until 20:40. The file agent could run no check in its first task. The store's agent's first start could run no check at all and was thrown away.",
                 "The runtime was killed for lack of memory at 20:32. The store's agent started again from nothing at 20:47, with a wrapper that worked and most builders finished. The file agent had worked since 20:24 beside the builders. The machine's load was not read for the trial; pass D's builder, at work that evening, read 10 to 15 for most of its pass and 26 at its turns.",
                 "One lock for the whole check: the store's agent waited 142 s and 151 s behind the file agent's checks, and the file agent's check for its first task waited 318 s behind the store's agent's.",
                 "Each call of the store's command line is a new JVM of 6 to 16 s.",
                 "In the first task the store's agent ran the trial's quick check on the untouched tree and used its list of 51 lines as “the best map of what depended on the number”. A builder had made that list from reading every 255, 256 and 257 of the tree. The file agent had no working check in that task.",
                 "One run each. A second run of either could differ by more than the two differ from each other.",
             ],
             "src": "LOG.md at 20:32, 20:40 and 21:37; " + R + T_ + "account-s-first-try.md"},
            {"type": "list", "title": "Read from the two trees, and from the store agent's account",
             "items": [
                 "The two agents made nearly the same changes. In the first task both raised max-act-bytes to 22,118,400 and :run-start-places to 300 by their own judgment, since the code's own words derive both from the limit. The second task's changes are the same, line for line.",
                 "In the third task the store's agent left a fault that the check cannot see. It also renamed the keyword :next-stamp in one file of the proofs, “since a scan found no other reader of it”. There is a reader, outside the trees that were in the store: a judge under src/proposal/, and the file's own docstring says that the form is the judge's. The file agent left the keyword alone for that reason. The examiner found this by reading. It belongs to the arm and not to the agent: what a search of the store does not find was taken as not there, and the store held five trees of a repository that has more.",
                 "It is still read and not run, and no run can show it today. Late in the night the session ran the judge on a tree with nothing changed, having guessed that it would pass there. It does not: its probe fails and 240 of its 240 histories break at their first steps. The same docstring says why, and the session had not read that far: the judge's model is older than the store's act of six parts, and a run of 2 December failed in the same way. So nothing that passed before the trial fails after it; the renamed keyword is one more thing to mend on the day the judge is brought up to the store.",
                 "Both agents also changed proofs that the whole check never runs: the door's and the module's in the first task, the command line's pure proof in the second. Both say so in their accounts. The session ran the three afterwards, on a tree with nothing changed and on each agent's tree, the guess written first. All nine runs pass: 51 checks and none failed in the command line's pure proof, 292 and none in the door's, 511 and none in the module's, the last two on Rama's in-process cluster. Both agents had changed these proofs to the new limit themselves, so a pass says that the changed proof and the changed source agree through both gates: “an act of 300 facts is accepted, and each fact is a row; one of 301 is refused” passed in both trees. It does not say that every check that should have changed was changed.",
                 "What the store's agent asked for at the end: a search narrowed by path or by a pattern to leave out, a write to many parts in one call (the rename was 9 calls, the limit 27), and a way to run one proof.",
                 "Two faults of the bench showed. Writing a markdown section back turned its kind into plain lines with no name. And the first task's tree lost the last newline of one README.",
                 "A symbolic link comes out of the store as a plain file that holds the link's path.",
             ],
             "src": R + T_ + "diffs/, account-s.md, judge-run.txt and unrun-proofs.txt"},
            {"type": "list", "title": "An answer to the sheet's line, as far as the night reaches",
             "sub": "A view of the session, not a run. In the order of what each would save.",
             "items": [
                 "Nearly all of a checked change is the whole check, and nearly all of the whole check is one proof: four and a half minutes on a quiet machine, against ten seconds for the other three together. That cost is the same with files, and it was most of what both agents waited on. Two things follow, and neither needs the store. Which proofs a change can move is known from the ns forms: half of the 96 commits change no code in a file that the slow proof loads. And the proof itself is the first thing to look at; it is Sid's. Second comes what the store adds: of a turn of 5 s on a quiet machine, the act took a fortieth of a second, the tree out of the store 2.5 to 2.9 s, which files do not cost, and a JVM for one small check 2.3 to 2.6 s. Not built, and the session's guess for the next sheet: a process that stays up, holds the code, takes a changed part from a watch and loads it, and runs the proofs that load that part's file. Its pieces were each measured once: the act 0.02 s, the push to a watcher 0.23 to 0.26 s, the changed namespace loaded again 0.04 s, one proof's 754 checks 2.7 s. What joins them was not built, and the whole build from the tree stays as the check that counts.",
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
            "Softland's own: that so many of the changes to a function are changes of its prose alone: 55%, and 32% without the three largest commits, where every other repository is under 15%. Plain values, part for part, are changed as often as computation in Softland and half as often or less elsewhere; against functions of their own size it is 1.2 to 1.4 in Softland, 1.6 to 1.9 in penpot and 0.9 to 1.0 in clj-kondo, and no other repository has more than three changes to plain values. Shared, as far as six repositories can say: a small share of the definitions is data by its form.",
            "Whether a table is changed more often than a function of its size is no general sentence either way. Of the five repositories with ten tables or more, Softland among them: more often in three (1.4 to 1.8 times), less often in one, never in one.",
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
             "sub": "The repositories with ten tables or more. Part for part: size is not held here.",
             "rows": [
                 {"name": "clj-kondo", "small": "23 tables; two carry 21 of the 27 changes", "value": 3.22, "label": "3.2 times", "quiet": True},
                 {"name": "Softland", "small": "14 tables; two carry 36 of the 85", "value": 3.04, "label": "3.0 times"},
                 {"name": "penpot", "small": "467 tables", "value": 1.20, "label": "1.2 times", "quiet": True},
                 {"name": "sci", "small": "10 tables", "value": 1.19, "label": "1.2 times", "quiet": True},
                 {"name": "next-jdbc", "small": "12 tables, none changed in 37 commits", "value": 0, "label": "0", "quiet": True},
             ],
             "src": R + O_},
            {"type": "bars", "title": "The same, against functions of the tables' size",
             "sub": "The parts as they stand at each head, in six bands of bytes; a change counts in the band of the part's bytes after it. 1 would be equal.",
             "rows": [
                 {"name": "Softland", "small": "14 tables; 1.5 with each part's life counted", "value": 1.81, "label": "1.8 times"},
                 {"name": "penpot", "small": "467 tables; 1.7 by a second cut into bands", "value": 1.75, "label": "1.7 to 1.8", "quiet": True},
                 {"name": "sci", "small": "10 tables, 14 changes", "value": 1.43, "label": "1.4 times", "quiet": True},
                 {"name": "clj-kondo", "small": "23 tables; six of over 4,000 bytes take 24 of the 27 changes", "value": 0.63, "label": "0.6 times", "quiet": True},
                 {"name": "next-jdbc", "small": "12 tables, none changed in 37 commits", "value": 0, "label": "0", "quiet": True},
             ],
             "src": R + "change-rate/by-size.txt (by_size.py); each repository's parts at its head are in other-repos/, stock-parts.tsv.gz",
             "after": "Counted after the examiner's second read, with what was expected written first and the examiner's own numbers known: no guess. The other repositories' rows cover a window at the end of a history of years and give no lives, so they are held on the parts at their heads. In clj-kondo a table is eight times the size of a function: by part its tables looked changed three times as often, and held against the 26 functions of over 4,000 bytes they are changed less often. The second form drew a division by bytes here (1.2, 1.4, 2.1, 0.4 and 0 in this order), which takes no size out. The limits: four repositories with a rate at all and few tables in three of them, windows from seven weeks to two years, a rule that reads form and not meaning (it sees a little over half of sci's code), and no row checked by hand."},
            {"type": "table", "title": "Six questions that any import answers",
             "sub": "A view of the session, not a run.",
             "head": [{"t": "the question"}, {"t": "for code"}],
             "rows": [
                 ["the cut: what is one thing", "a parser gives it exactly"],
                 ["identity over time: what makes it the same thing tomorrow", "three rules ran; none is free"],
                 ["order: where it stands among its neighbours", "has meaning in Clojure; failed its first two-writer case"],
                 ["references: what points at what", "as good as the tool that knows the language"],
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
                 [6, "the tree as it was at a stamp", "the current fact at each place", "all 258 acts of a lane read, and the 70 up to that commit's stamp applied in order, for one past tree", READ],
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
            "Twenty-nine guesses. An outside view pointed out that several could not fail, so those are marked: they follow from how the store or git is specified and say nothing about anyone's judgment.",
            "Over the ones that could fail, the session was right about how much of the code is data by its form, how far the tools reach and the size of the diff, and wrong about almost every cost: facts for a commit, which rule of identity is cheapest, how much of a file a commit touches, what keeping the prose apart saves, and how often plain values change. Late in the night it guessed a quiet machine too slow, and that age would matter in the change count, which it did not. On how much slower an agent is with the store alone its guess has no answer. Twice in the last hours it measured before it read what the repository says of the same thing: the judge's own file says that its run fails, and the proofs' page says how long the slow proof takes. Each was one search away.",
        ],
        "figures": [
            {"type": "table", "title": "Guess, what ran, and whether it held",
             "head": [{"t": "", "num": True}, {"t": "the guess, short"}, {"t": "what ran"}, {"t": ""}],
             "rows": [
                 G(1, "at least 99% of text files come back from parts; at most five forms over the limit", "3,551 of 3,551; two parts over, both data", chip("held-yes", "held", "the first half could not fail")),
                 G(2, "at least 98% of Clojure files are cut by the parser", "809 of 814", chip("held-yes", "held")),
                 G(3, "the median commit writes 30 facts or fewer; a move costs the name rule over 20 times", "99 and 148 facts; 18.5 times", chip("held-no", "not held")),
                 G(4, "the tree from the store passes the same proofs; a turn under 15 s, over 80% of it JVM and proof", "the same counts in five proofs; turns of 18.2, 14.3 and 18.9 s at a load of 26, 45 to 72% of them JVM and proof; on a quiet machine 4.9 to 5.4 s and 44 to 49%", chip("held-partly", "partly", "the proofs could not fail; under 15 s on a quiet machine only; the share in neither set")),
                 G(5, "10 to 20% of definitions are values and tables; computation over 85% of the bytes", "10.3%; 76.5% of the bytes", chip("held-partly", "partly", "the first at the edge; the second not")),
                 G(6, "60% or more of the uses point outside", "59.0% from all of the kept trees; 79.2% from the kept source alone", chip("held-partly", "at the line")),
                 G(7, "70% or more of the program's lines know no format", "77.6%, by the session's own sorting", chip("held-yes", "held", "weakly")),
                 G(8, "the id as content: past trees by reads alone; 1.5 to 3 times the facts", "yes; half as many facts", chip("held-partly", "partly", "the first half could not fail")),
                 G(9, "the second turn: a runtime made from the tree out of the store takes the code in and gives it back", "three times yes: it started, took 112 acts, gave git's ids back", chip("held-construction", "could hardly fail", "the first tree was already git's")),
                 G(10, "the six two-writer cases, cell by cell", "every cell as guessed", chip("held-construction", "could not fail")),
                 G(11, "values and tables take 5 to 12% of the changes; tables at least twice computation; values less", "10.6 to 12.5%; 3.0 times part for part, and 1.5 to 1.8 against functions of their own size; values equal", chip("held-partly", "partly", "at the edge; held by part, not against size; not held")),
                 G(12, "at least 30% of the changes to computation are prose only", "55.4%; 31.8% without the three largest commits", chip("held-yes", "held")),
                 G(13, "the trial: both agents finish; the store's agent takes at least twice the time; fewer bytes read on two tasks, more on one", "both passed the trial's check in all three, and the store's agent renamed a keyword that a file outside the kept trees reads (no run shows it: guess 26); on time the run says nothing; characters given to the agent: more on the first task, fewer on the other two", chip("held-partly", "partly", "held, as far as the check sees; no answer; held")),
                 G(14, "a median commit's changed parts are under 15% of its files' bytes", "37.5%", chip("held-no", "not held")),
                 G(15, "the diff 1.5 to 2.5 MB; whole files 5 to 9 times; parts 2 to 4 times; prose apart 55 to 75% of parts", "1.6 MB; 8.2; 3.5; 86%", chip("held-partly", "partly", "the diff held and the two ratios follow from it; the last did not")),
                 G(16, "other repositories: values and tables 5 to 15%; tables one to two times computation; prose only under 15%", "three of six; two of the four with ten tables or more; six of six", chip("held-partly", "partly")),
                 G(17, "git with a file for each part stops in case 2 alone", "as guessed", chip("held-construction", "could not fail")),
                 G(18, "own merges: different files in at least 70%", "2 of 3 merges", chip("held-no", "not held", "three merges are no rate")),
                 G(19, "a second rater agrees on at least 90 of 100", "100 of 100", chip("held-yes", "held")),
                 G(20, "the matcher is right in 98, 95, 80 of 100 by rung", "50 of 50; 46 of 50; and 42 of 50 were gaps", chip("held-partly", "partly", "for gaps the question has no sense")),
                 G(21, "what a change to declared data is made of: plain values and plain rows at least half; code in a changed row 30 to 40%; fields or kind at most 15%; of the tables, code in a changed row at least 60%", "78 of 140; 39 of 140 (28%); 6 of 140; 38 of 64 (59%)", chip("held-partly", "partly", "held, and nearly settled beforehand; just under; held, as a floor; just under")),
                 G(22, "on a quiet machine: a turn 6 to 10 s, 55 to 75% of it JVM and proof; the whole tree 2 to 4 s, one file 0.5 to 1 s, the act under 100 ms; the proof that sees the change 15 to 40 s alone; in a JVM that stays up, under 8 s with all loaded again, under 2 s with the one namespace", "4.9 to 5.4 s, 44 to 49%; 2.5 to 2.9 s, 0.6 to 0.9 s, 22 to 24 ms; 5.7 to 7.6 s; 3.9 s; 2.7 s", chip("held-partly", "partly", "not held (faster, and a smaller share); held, all three; not held (faster); held; not held")),
                 G(23, "the change count held against age: a table is at least a quarter older than a function; tables against computation 2.0 to 2.9 for each commit lived, 0.8 to 1.2 by byte; a function in its first week is changed at least twice as often as past its 30th day; past the 30th day tables at least 3 times computation, in the first week at most 2", "31 against 20 days; 2.2; 1.1, by a division that takes no size out; 1.06 times; 2.4; 1.8", chip("held-partly", "partly", "held; held; held, and says nothing; not held; not held; held")),
                 G(24, "at least 80% of the slow proof's time is in at most three of its tests", "246 of 258 s in three of 22 tests", chip("held-yes", "held")),
                 G(25, "the slow proof loads 40 to 60% of the 48 source files, all the store's; 50 to 70% of the 96 commits change code in a file that it loads; of the trial's tasks the first and third changed such a file and the second did not", "13 of 48, all the store's; 47 of 96; the first did, the second and third did not", chip("held-partly", "partly", "not held (fewer); just under; held, held, not held")),
                 G(26, "the judge's own run: on the untouched tree the probe passes and none of 240 histories breaks; the same with the file agent's third change; with the store agent's, at least 200 of 240 break a statement of the read by stamp", "untouched: the probe fails and 240 of 240 break at their first steps, as the target's own docstring says of a run of 2 December, which the session had not read; the other two trees were not run through", chip("held-no", "not held", "not held; no answer; no answer")),
                 G(27, "the proofs that the trial's check does not run, on the untouched tree and on each agent's: no check fails in the command line's pure proof, the door's (292 checks) or the module's; the module's takes two to six minutes; one in three that something fails in an agent's tree", "51, 292 and 511 checks and none failed, in all nine runs; the module's proof 86 to 93 s", chip("held-partly", "partly", "held, held, held; not held (faster); nothing failed")),
                 G(28, "the slow proof as it stood at earlier commits: under 20 s on 12 October, its largest test under 10 s; under 30 s on 21 November; at least 60 s on 22 November; at least double from there to the subject, with the largest step on 2 December. Continued when the first runs were known: under 120 s on the evening of 27 November; at least 200 s at the commit of that night that wrote the proofs again; the next within 15% of 28 November's. Once more: at the commit between, where the rights query came into the source, some check fails", "9 s and 6.6 s; 12 s; 31 s; 31 s to 252 s (258 s in the run that the guess knew), and the step is one night, 87 s to 317 s; 87 s, 317 s, 323 s against 315 s; the proof does not load there, and no check ran", chip("held-partly", "partly", "held; held; not held; held, and not held (the step is at 28 November, not 2 December); held, held, held; not held as written")),
                 G(29, "where the slow proof's time goes, by the JVM's sampler: the innermost frame of Softland's is the store's source in at least half of the samples; of those, at least half in the code that works out rights; the frame at the top is Clojure's or Java's in at least 80%, and hashing and equality are under 20%", "69.7% (58.7% without the proof's own use of the store's order of keys); 5%, and 39% counted as widely as it can be; 81.8%; 26.4%, and the set of worlds seen 20.9%", chip("held-partly", "partly", "held; not held; held; not held")),
             ],
             "src": "LOG.md (each guess at its time) and the report's table",
             "after": "What was expected of the count against functions of the same size (1.4 to 1.7 with lives, 1.9 to 2.3 for code; it ran 1.47, and 2.04 to 2.09) is not in the table: the examiner's own numbers were known when it was written, so it was no guess."},
        ],
    })

    # ---------- research ----------
    blocks.append({
        "sheet": None,
        "title": "What research could come of it",
        "prose": [
            "The test the session used: a sentence that could have turned out false, a way of checking it that someone else can repeat, and people outside the project who did not already know the answer. From tonight's runs as they are, none. The claims that held could not have failed. The numbers that could have are from one repository, or from a first count over six others in which no row was checked by hand. And nobody read a paper in full.",
            "The examiner, asked to break this judgment too, found it right, “and not too modest”, and found two places in the first draft that were still too proud. Both are changed. Its second read found the second form wrong in the other direction about the outside view's proposal, which does predict a direction; that row is changed too.",
        ],
        "figures": [
            {"type": "table", "title": "Six kinds of thing, and the session's view of each",
             "sub": "A view of the session, not a run.",
             "head": [{"t": "what"}, {"t": "the view"}, {"t": "what it would take"}],
             "rows": [
                 ["knowledge for building Softland", chip("held-yes", "yes, now", "the real yield"), "nothing more: what the store lacks, sorted by whose each is; the order of a kept run against the gate rules; the blank gap; the grain; that what changes in a row of the store's tables is code; who may change which of the code's data; that one proof is nearly all of the whole check, and that half of the commits cannot reach it"],
                 ["a measurement: where do changes go, and what are they made of", chip("held-partly", "perhaps"), "git alone, days. Less is left of the first draft's sentence, and what is left stands in part: “a table that holds code is changed about one and a half times as often as a function of its size” could turn out false, and four repositories with a rate, few tables in three of them and one against, do not carry it. The prose is Softland's own. The count of rows is 140 changes in one repository, and most of it follows from its own rule. Age is held for Softland and shows nothing in a code base of two months. Worth a week only if a reading of the field that mines repositories finds the count by class of definition missing"],
                 ["a controlled comparison: what a write is checked against", chip("held-partly", "a proposal, not yet a test", "the outside view's"), "it has a sentence that could turn out false: the outside view expects “fewer false stops at the finer grain” and “no fewer misses”. What it lacks is the size: “removes X of the needless redoing” has no number for X. The second form said that it predicts no direction. That was wrong: the examiner's error first, and the session's for taking it over unread. Six to ten weeks of building, and paid runs that the outside view put at “a few thousand to low tens of thousands of dollars”. Tonight adds one merge, which gives no rate: 9 files in common, the same part in 7, and git's lines stopped in 2, all inside one pair of sides, which a check by file and a check by part stop alike. Spending is Sid's alone, and the session does not ask for it"],
                 ["an essay on a system that holds its own source", chip("held-no", "not yet"), "two or three months of the store as the place of truth for real work. Tonight one agent worked in it for half an hour"],
                 ["a benchmark", chip("held-no", "no"), ""],
                 ["the way of working: a guess before each run, an outside view that sorts what could fail, an examiner set on the report", chip("held-partly", "keep as practice"), "the examiner found sixteen things after the session's own review had passed the report, and thirteen more in the second form, three of them errors that it had brought in itself the first time. So an examiner's finding is a claim to be checked like any other, and the session took three unchecked. One night is no evidence for a method"],
             ],
             "src": "the report, " + R + "related-work/VIEW.md, " + R + "examiner/FINDINGS.md and FINDINGS-2.md"},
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
            {"type": "table", "title": "Three sentences drafted from the sheet's whys, to pick from, change or throw out",
             "sub": "Each could turn out false. The numbers in them are the session's guesses, not findings. Every one still lacks two of the six lines, which only Sid can write: what he would do differently, and who checks.",
             "head": [{"t": "the sentence"}, {"t": "against"}, {"t": "tonight"}],
             "rows": [
                 ["An agent with the store alone gets small changes to Softland's code past the whole build, with nothing broken outside the trees it was given, as often as an agent with files, give or take two tasks in twenty, and in at most one and a half times the time from its start to the passing of its last check.", "files; twenty tasks, three runs each, both agents under one load, with checks that neither wrote and neither can read", "3 of 3 passed the trial's check for both; the store's agent left one fault outside the kept trees, which no run shows today; nothing on time. It tests the tool over the store as much as the store"],
                 ["Of the changes made in a month to the things I would call understood (Sid lists them first), at least 80% are a row added, removed or changed, with plain data in it.", "nothing: a function has no rows. It turns on his list and not on a run", "for what the session's rule calls plain values it holds by what a plain value is; for the tables it fails (8 of 64)"],
                 ["A change to one definition is checked by every proof that loads its file in under ten seconds, nine times in ten.", "tonight's whole check: four and a half minutes and more", "a target for something not built, and false today for the 13 files that the read path's proof loads. A process that stays up does not change that; the proof does. For the other files tonight's pieces say that it is within reach"],
             ],
             "after": "The second form had a fourth sentence, on two writers. It is withdrawn. The session held it false when it wrote it; its second half was already false by the night's own case 5; and its numbers counted files inside one pair of sides, where the sentence counts pairs."},
        ],
    })

    # ---------- whose to decide ----------
    blocks.append({
        "sheet": None,
        "title": "What is whose to decide",
        "prose": [
            "The report ends on this, with the grounds for each line and the hostile case that the examiner put to it. Nothing here was built or written into a page of decisions. The lines are sorted by whose each is: Sid's (a rule of the store, one of the store's own forms, spending), and theirs: whoever writes code into a lane, with a default that Softland owes them as data they can change. The examiner's second read moved one line from his to theirs, the names of the keys.",
        ],
        "figures": [
            {"type": "table", "title": "Sid's, with the session's position for him to turn",
             "head": [{"t": "", "num": True}, {"t": "what"}, {"t": "the session's position"}],
             "rows": [
                 [1, "an order of three things: a kept run of this study, the gate rules that this study asks for, and the rules' edition", "the way to mark the rules' edition first; then the gate rules; then this study's log, kept. By a session's pick of 2 December, his to turn, no gate rule changes after the first kept act until the rules' edition can be marked. A study that asks for changes to the gates is a poor first kept act. His own words when he handed the question over lean the same way: “what is pending on a5 that might require later on to fix it i would rather do it now”"],
                 [2, "two writers of one thing", "his direction of 27 November, given on conflicts that come from permission: such cases “should be raiesed and decisions lay on that group or lane”. How both are kept is not designed: C3 on the open page. The first step is in Softland's own tools: a writer says what it read"],
                 [3, "a read as of a stamp", "put off on 14 October: “time travel will do later”. When it comes: a stamp for each lane, since lanes have no order among each other; and a place where a read may stand between whole groups of acts, since a stamp inside a commit of several acts gives a tree that never was. That is a third job, beside who may see a group and what is taken or refused together"],
                 [4, "the floor's own tables, made from facts", "possible at build, and not where to start. Start with one default of one tool that those who use Softland would choose, kept as facts and read at run: how the command line reads a bare word"],
                 [5, "a module beside the store that makes facts from the log", "his, since it changes what stands beside the store. For Softland's own code, not before the store is the place of truth for code"],
                 [6, "spending on a comparison", "the session does not ask for it"],
             ],
             "src": "the report, “What is yours to decide”"},
            {"type": "table", "title": "Theirs, with the default that the session would give Softland's own lanes",
             "sub": "Not rules of a gate: the store took every one of them tonight unchanged.",
             "head": [{"t": "", "num": True}, {"t": "what"}, {"t": "the session's position for the default"}],
             "rows": [
                 [1, "what makes a piece of code the same thing tomorrow", "one choice for all the lanes that are read as one, shared by their writers and readers, as a fact that tools agree to read. Where the store is the truth: an id of its own, given at birth. While git is the truth, which is today: the id from the name. For code that never changes once written: the id as content"],
                 [2, "whether the docstring has a place of its own", "no split at write: a reader with a parser draws it. A builder told a change of prose from a change of code for all 2,799 changes, from the two texts alone"],
                 [3, "where the facts live that can be computed: the uses, code made from a model, a proof's result", "a range. The reader computes at read; or a tool writes them as facts and says what each was made from; or a module beside the store makes them from the log, which is Sid's. For Softland's own code the first, for now. The second is a cache by the project's own word, to be examined by a new session before anyone builds on it; and never facts with no word on what they were made from"],
                 [4, "a blank between two things, and a header", "a blank gap gets no thing. A header in a comment is the cut's choice: a thing, or it hangs on the form after it"],
                 [5, "the names of the keys", "theirs by his decision of 28 November: “A fact's key is an id: a readable keyword or a UUID”, and a lane may make a key a thing of its own. The second form called the names his and proposed a prefix, which goes against that decision. The default: keys as things of the lane, with their names as facts on them, so that a rename touches no fact"],
             ],
             "src": "the report, “Theirs, with a default that Softland owes them”"},
            {"type": "list", "title": "Decided already",
             "sub": "Named so that nothing above reads as a new question.",
             "items": [
                 "An experiment's log is kept for good (2 December).",
                 "“time travel will do later” (14 October).",
                 "“What one gate puts in order is a lane”; “layer” stays Sid's word, for a group of acts of any size (25 and 27 November).",
                 "Each lane holds a copy of each grammar that it uses, and a gate reads it on its own task (7 October). Not built.",
                 "A fact's key is an id, a readable keyword or a UUID, and a lane may make a key a thing of its own (28 November).",
                 "Not decided, and named here so that it is not read as decided: two writers of one thing. His sentence of 27 November is about conflicts that come from permission, and it gives a direction.",
             ],
             "src": "src-store/README.md, the Decisions sections; the permissions page, question 10"},
        ],
    })

    return {
        "meta": {
            "kicker": "Experiment Sheet 1 · run 5 to 6 December 2026 · subject: commit 26937a0e",
            "footer": "Every number is from a run of the night and names its file under src/proposal/code-in-softland-2026-12-05/. One repository, one machine, one run of each thing unless said. Views are marked as views.",
        },
        "provenance": (
            "The report, and the figures of this page, are in their third form. An examiner was set on the first and found sixteen things wrong or said too strongly. It read the second and found thirteen more, three of them in what the session had taken over from its first read without checking. The notebook goes through all of them one by one. Nobody has tried to break this third form. Five things in it the examiner never saw: the turn's times on a quiet machine, the slow proof timed test by test, which commits can reach that proof, and the change count held against age and against size. After 22:40 five more went in that nobody but the session has seen: a builder's check of the numbers against their files (seven changed), the proofs that the trial's check leaves out, the judge's own run, the slow proof as it stood at ten earlier commits, and a sampler's count of where its time goes. A second builder then held the numbers of these five against their files and found six small things, all changed."),
        "sheet": {"look": "Curious what it would look like"},
        "findings": [
            {"t": "The code sits in the store as text and comes back as the same files.",
             "d": "3,551 text files went in as 59,752 parts and came back with git's id for each. The tree from the store built and passed the store's proofs. What was never written did not come back: a file's mode.",
             "how": "Ran. It could hardly have failed: a cut that tiles a text gives the text back."},
            {"t": "Half of the changes to a function here are changes of its words.",
             "d": "Over 96 commits, 57% of the changed parts changed in the docstring alone. One merge carries more than half of those changes; without the three largest commits it is still 38 to 40%. Docstrings are 35% of the source's bytes.",
             "how": "Ran. Softland's own habit: under 15% in six other repositories."},
            {"t": "A table that holds code is changed one and a half times as often as a function of its size.",
             "d": "14 of 1,160 definitions, changed mostly as code. Part for part it is three times, but a table is the larger and the older thing, and larger and older parts are changed more. Held against functions of its own size over each part's life: 1.5, and 2 for changes of code. Two of the fourteen carry 36 of the 85 changes.",
             "how": "Ran. The second form divided by bytes and said 1.2; the examiner showed that a division by bytes takes no size out. In four other repositories with ten tables or more, on the parts at their heads: 1.4 and 1.7 to 1.8 in two (Softland that way 1.8), 0.6 in one, and in one no table changed."},
            {"t": "In the tables, what changes in a row is code.",
             "d": "Of the 64 changes of code to the tables, 54 changed rows that hold code or name a function, and 8 changed rows of plain data. So a record for such a row holds code as text, or points at code.",
             "how": "Ran, with a guess written before it. Only this number of the count was open: that 129 of the 140 changes to declared data changed rows follows from the count's own rule, as the examiner showed. One repository."},
            {"t": "A part is finer than a file and coarser than a line.",
             "d": "In the one real merge where both sides changed the same files (9 files), both changed the same part in 7. Git stopped in 2 and merged 5 with no word.",
             "how": "Ran, on one merge."},
            {"t": "In a lane that two writers share and that already holds the place, the careless writer wins.",
             "d": "A write that names nothing it replaces becomes current. Sent last, it covers the careful writer's text. Sent first, it makes the careful writer, who named the fact that it read, the one refused.",
             "how": "Ran once each. It follows from the store's own model page."},
            {"t": "An agent with the store alone, and no file, got the same three small changes past the trial's check as an agent with files.",
             "d": "The check is the session's: a check for the task and the store's four pure proofs. It does not show that nothing else is wrong, and in the third task something is: the store's agent renamed a keyword whose reader lies outside the trees that were in the store. No run shows it: that reader's own run fails before any change.",
             "how": "Ran once each, under conditions that were not equal. On time it says nothing: the two clocks do not end at the same thing."},
            {"t": "One proof is nearly all of the whole check. On 12 October it took nine seconds, and its page still says “a few seconds”.",
             "d": "The read path's pure proof takes four and a half minutes in this container; the store's other three pure proofs take ten seconds together. Run as it stood at ten earlier commits: 9 s on 12 October, 87 s on the evening of 27 November, 317 s at a commit of the night that followed. In that step the worlds that it walks multiplied five to thirteen times, by its own count, when a read's rights became a query of their own. A sampler puts two fifths of its time in one function of the store, which works out what a read wants from nothing in each step. It loads 13 of the 48 source files, and 47 of the 96 commits change code in one of them.",
             "how": "Ran late, each with a guess written first; the history only because the session read the proof's own page at 22:58. Nobody has examined it. It needs no store."},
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

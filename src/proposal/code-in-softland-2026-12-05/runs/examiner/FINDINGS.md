# The examiner's findings on REPORT.md

(Saved by the session from the examiner's hand-back, word for word: the examiner could not write
a file itself. What the session did about each finding is in LOG.md, in the entry after the
examiner's hand-back.)

Line numbers are the report's at commit `37c0071` (21:06 UTC, 926 lines); it changed twice while I
read, and I read the changed places again. Marks: **wrong**, **more than shown**, **not his words
or not decided**, **does not follow**, **missing**. "Mine" marks a count I made with a small script
over the run files (`sort.edn`, `changes.edn`, `log.edn`, `matcher-labels.tsv`); nothing was run again.

## Findings, heaviest first

1. **missing; goes against a Decisions section.** L777 "run the program against your depot when you
   want the study kept there". The Decisions of 2 December, entry 6 (`src-store/README.md:1700-1717`),
   hold a session's pick that is his to turn: "No gate rule changes after the first kept act until
   the way to mark the rules' edition is built", and it names what that holds back, "both kept in
   one lane" among them. So a kept run first freezes what position 4 asks to build, and the gate
   rules in the list of lacks (a write only if the place is empty, a check of `:based-on`, an
   uncover). The same section asks for his word on the end of a run "before the first kept act"
   (1725-1731) and says of the machines, copies and backups for real data "was not checked"
   (1764-1767). Neither the report nor RERUN.md says any of it. Right: position 1 names the freeze,
   what it holds back, and the order of 1 against 3 and 4.

2. **not his words or not decided.** L88-89 and L818 say that two writers is decided ("not a new
   question for you"); L610-612 and L722-724 say that it "has 'conflict at read' as not decided;
   this use is a reason to decide it". The model page lists it under "Not decided, and not built"
   (`src-store/MODEL.md:393-403`); `src/proposal/OPEN-FOR-SID.md:304-313` (C3) calls it "a design
   not made yet". "The store takes both" is the session's proposal and its "Stands as" line
   (`PERMISSIONS.md:311-313, 455-465`); his words are that such cases are raised and that the group
   or lane decides. The quote at L809-812 starts mid-sentence and drops his frame, "its a question
   of permission conflict or permission leading to conflict". The report cites the open page
   nowhere, though C2, C3, C4 and A5 are its subjects. Right: one statement of what is his, what is
   a session's reading and what is not designed, with the open page's entries named.

3. **wrong; more than shown.** L43-44 "The three other repositories with enough tables to count
   show the same direction", L550 next-jdbc "(too few)", L695 "the sentence that survives is about
   tables". The builder's file has four such repositories: next-jdbc has 12 tables, more than sci's
   10, none changed, ratio 0.00, not marked as too few (`runs/other-repos/RESULT.md:100, 146-150,
   166-170`: "three of the four"). clj-kondo's 3.2 is two tables with 21 of 27 changes
   (`LOG.md:691-692`); sci's classes see half its code (RESULT:129-133). In Softland the factor is
   mostly size. Mine: a table is 1,532 bytes on average and a computation part 615; for each KB
   tables are changed 3.96 times and computation 3.25 (1.2 times; about 2 for changes of code); in
   every class the rate climbs with size (computation: 106 for each 100 parts under 200 bytes, 657
   over 4,000); two tables carry 36 of the 85 (`runs/change-rate/RESULT.md:166-167`). My join by
   path, kind and name reaches 1,827 of 2,079 and 77 of 85 changed rows. Right: give it by part and
   by byte, say three of four, and name the two tables.

4. **does not follow.** L68 "it is where the change is": the builder has values and tables at
   "11.4% of all changes (10.6% of changed parts): about their share", and computation at 74 to 78%
   (`runs/change-rate/RESULT.md:509-512`). L71-72 "So what those who use Softland may choose is
   CRUD already": L366-368 says "tonight did not look there", and the one case of his that the
   report quotes (L885) is such a choice that sits in code. L353-354 "these are the parts that
   change most" is said of 70 definitions; the plain numbers among them changed only in their
   docstrings, once (RESULT:507-508). The sort of the 119 by name has no run file. Right: say that
   tables change most for each part, that the tenth takes a tenth of the changes, and that what
   users may choose was not surveyed.

5. **goes against a Decisions section.** L72-74 "cannot be read from the store at run", L873 "at
   run it cannot be facts". Decisions of 7 October, entry 5: "Each layer holds a copy of each
   grammar it uses; a gate reads on its own task" (`src-store/README.md:268-274`; not built,
   `MODEL.md:410-414`). So part of what the report calls the model is, by his decision, facts that
   a gate reads at run. The class "the floor" is a sort by name (`LOG.md:821-824`). Right: narrow
   "cannot" to what is needed before a first fact can be read, and name that decision.

6. **not his words.** L257 "Three identities came out, as you said in June". His line answers a
   quoted page that names Git, names, and the reference graph (`vision/LOG.md:161-173`; his own:
   "path, but also git level changes"). The report's three are the name, an id of its own, and the
   content. An id of its own is not among his, and the reference graph is not among the report's.
   Right: call the three rules the session's, and keep his line as the question it is.

7. **goes against a Decisions section.** L192 "a lane as the unit of permission", L208-209 "A lane
   is the store's unit of order and of permission". On 27 November he took "and shows to its
   members" out of the lane's sentence: "What one gate puts in order is a lane"
   (`src-store/README.md:1199-1208`). The review page's first case is this id doing those jobs
   (`design-pitfalls/SKILL.md`, question 1). Right: "unit of order; today a permission's default
   group is a lane".

8. **wrong; more than shown.** L424-425 and L628 "13 to 24 s a turn ... the proof and its JVM 50 to
   60%". The three turns in `runs/pass-d/log.edn:14` sum to 18.2, 14.3 and 18.9 s, with the proof
   at 45%, 50% and 72% (mine); 24 s is the slowest tree of one turn with the slowest proof of
   another. The turn's proof is act-proof, which gives 125/0 at 256 and at 300: it cannot see the
   change. The proof that does is one of four, minutes under that load
   (`runs/pass-d/RESULT.md:19-22`). L487-490 "The build is the cost of a turn, and the store is
   not ... to run every check": bringing the tree out of the store was 5.2 to 10.0 s of each turn,
   which files do not pay, and one proof ran. Right: the three sums, the name of the proof, and the
   store's reads as a cost of the turn.

9. **more than shown.** L49-51 "In a lane that two writers share, the careless writer wins in both
   orders". So only where the lane already holds the place; where it does not, the act sent last is
   read, whoever wrote it (`runs/two-writers/RESULT.md:194-206`). L474 "both taken; the careless
   one is read in both orders": with the careless act sent first the careful one is refused
   (RESULT:198). L502-503 "safe only if every writer names what it read": in the fresh lane both
   carried what they read in `:based-on`, neither could name the base's fact in `:replaces`, and
   the first was lost with no word (RESULT:55-57, 126-130). One file, one run for each order.
   Right: put "that already holds the place" into the sentence.

10. **wrong.** L595 and L825 "no read gives `:based-on` back". The command line's `raised` reads
    it by a read of the act at its stamp (`src-command/softland/command/main.clj:598-607, 641-647`),
    and the model page says the read of a lane's acts gives the act whole to whoever may read it
    (`MODEL.md:353-359`). The same row of the report says that the clash showed because the acts
    carried it. Right: "a place's answer does not carry it; a second read of the act does".

11. **does not follow.** L284-288 "A gap is what lies between two things ... have no thing for a
    gap", and L685 "that a gap is no thing". Mine, from the labels held against the rungs, by the
    labeller's own notes: blank gaps have no identity (42 and 20 rows); gaps that hold a section
    or file header were judged as things: 7 of the 8 "same" by equal text, 22 of the 46 "same" by
    near-equal text, all 3 "not" and the 1 unclear (`LOG.md:621-623`). A header hung on the form
    after it goes when that form moves. Right: say "a blank gap", and that headers were judged as
    things.

12. **more than shown.** L275 "the cause is a fault in the session's own matcher" stands on a
    count (25,930 of 36,452 replacing facts are `:part/order`); the builder: "Not changed and run
    again" (`runs/pass-c/RESULT.md:83-95`). L787-789: the default is the rule that wrote most in
    the only run; "given at birth", with no matcher, was not run at all; and "a rename is one fact"
    goes against the night's own case 5, where a rename was the part's text, its `:part/name` and
    each caller's text (`runs/two-writers/RESULT.md:71-74`), and against `c296a459`, where that
    rule wrote the most (780). Right: say that no run shows the default cheap or a rename as one fact.

13. **missing; more than shown.** Research kind 3, L700-712. Left out of the outside view: "this
    study does not need this store" (`VIEW.md:253-255`, `LOG.md:428-429`); its guess in money, "a
    few thousand to low tens of thousands of dollars" (VIEW:248-250), though spending is his alone;
    its threats (250-253); and three papers and one tool seen by title or abstract only, any of
    which "may already answer" it (328-331). L707 "A finer check catches silent merges and also
    refuses more": a part is coarser than a line, and against the file, the grain of the existing
    work, it refuses less (7 of 9 files, `runs/change-rate/RESULT.md:598-603`). "Catches" takes
    git's five merges as wrong; not checked (RESULT:658-659). Right: add the four things, and give
    the count against the file as well.

14. **not his words or not decided.** L90-95, L762-766: identity, the gap, the docstring and the
    key names are "choices of the tool", because "the store took all of them tonight unchanged".
    That shows they are no rule of a gate. The root page keeps for him "the form of a stored
    record ... anything that cannot be undone", and position 1 puts these forms into a log kept
    for good. L569 "Whether the store should have each is yours" hands him fourteen lacks unsorted:
    some are gate rules, some are reads that a session may build, and order is the session's shape
    at L867 and the store's lack at L537-539. Right: sort the list by owner, as the root page asks.

15. **wrong (small numbers).**
    - L324 "The four most-changed parts": the second is the `ns` form of `record.rows` (21), and
      `gate.decision`'s `ns` (17) is before `store-keys` (16) (`runs/change-rate/RESULT.md:139-146`).
    - L246, L630: 30,133 are distinct edges of all "kept"; 79.2% is of the 16,056 uses from kept
      source. Guess 6 was on kept-tree code (`PROTOCOL.md:264-265`): 59.0%, or 60.4% with Java
      (`runs/relations/RESULT.md:28-44`). "Held" should read "at the line".
    - L599 "the unused definitions of the kept trees": of `src-store` (531), and the answer was
      wrong for 7 functions with a `declare`, 20 against 13 (`runs/cut-c/RESULT.md:34, 43-56`). So
      "exact" at L251 is more than shown.
    - L562 "seven weeks to twenty months": two years for next-jdbc and sci (other-repos RESULT:136-142).
    - L38-39 "about 14% in two": ring's is its version text, 2.9% without (RESULT:122-129).
    - L607 "the first seven lines are one thing": the first line is the value for bytes.
    - L639 "three held": the two ratios follow from one unknown, since both numerators were known
      before the guess (`LOG.md:352-354`).
    - L311 "agreed on 100 of 100": no file under `runs/` holds the rater's answers.

16. **missing.** L671 "This part is in good order". Inputs that several results need are in scratch
    under `/tmp` and end with the container: the edges (`runs/cut-c/RESULT.md:5-6`), builder 4's and
    6's rows and the six clones (`change-rate/RESULT.md:14-16`, `other-repos/RESULT.md:16, 47-50`),
    the two-writer trees (`two-writers/RESULT.md:141-142`), the rater's answers. Also not in the
    report: that the session rewrote its own commits before the push (`LOG.md:851-870`), and that
    his limit on the two higher sessions was kept (`LOG.md:835`).

## The eight positions: what each still takes as given, and a hostile case

1. **The log in the live depot.** Given: a kept run costs bytes only. Hostile: finding 1; and the
   keys go in for good unprefixed (`PROTOCOL.md:105-106`: they "harden only if these facts go to a
   store that is kept"), `:ref/as` among them, the sketch name of a form not designed; the store
   cannot forget (`MODEL.md:387-389`).
2. **Identity.** Changed, not enough. Given: each tool chooses alone. Hostile: two tools with two
   rules in one lane, where the uses that one writes do not join the other's ids. Identity is what
   the writers and readers of a lane share, so it is the lane's. Also a writer that sends text
   carries no id (`VIEW.md:81-85`), delete and retype, and finding 12.
3. **A read as of a stamp.** Given: the code is one lane. Hostile: a read through `work` and `base`
   as of a stamp of `work`: between lanes there is no order (`MODEL.md:342-343`), and 14 October,
   entry 1, gave up one number for "as of" in every lane (`README.md:1063-1066`). A stamp inside a
   commit of several acts (40 to 46 of 97) gives a tree that never was.
4. **Two writers.** Given: his reply covers every case. Hostile: the command line's `write` names
   nothing (`main.clj:564-573`), so "became current over one that it did not name" raises on every
   plain rewrite by one writer; cases 3 and 5 are not one fact and nothing raises them.
5. **The prose apart.** Changed, not enough. Given: 55% is the rate (31.8% without three commits;
   December 24%, change-rate RESULT:133), and that the split is made at write. Hostile: builder 4
   told a change of prose from a change of code for 2,799 changes from the kept texts alone: the
   review page's question 5, drawn at read. The docstring rule took ring's version text for prose.
6. **Computed facts.** Changed. Given: he picks which facts get which. Hostile: a tool of someone
   who uses Softland wants a relation for its own language; the third way needs a module of ours,
   so that pick is partly theirs. The three cases wrote made code as facts, the middle way
   (`runs/pass-e/RESULT.md:216-218`).
7. **Key names.** No position is given, and whose they are is not said.
8. **The floor's tables.** Changed in direction; the premise is too wide (finding 5).

## The judgment on research

- "None" is right, and not too modest. Two places are still too proud: L695 (finding 3) and L700,
  "the one with a real claim": it is the outside view's, built from search summaries.
- The comparison is not formed well enough to test. Its arms mix a check at write against what
  was read with a merge after the fact (git's lines); nothing says how a false stop is told from
  a catch (joint tests); no direction or size is predicted; and the count that gives it "its
  shape" is two writes at one part in one merge, not a read. By the report's own four lines at
  L733-736 it has no sentence that could turn out false.
- What someone in that field says first (my view; I read no paper): "This is optimistic control
  with a read set, and you vary its grain. Grain was measured for people's merges for fifteen
  years: fewer false conflicts, no fewer missed ones (the view's rows 16 to 18). A check by file
  exists for agents (row 30). What do you predict beyond that, with what ground truth, and why in
  your store?" For kind 2: "divide by size and age; your classes are syntax; fourteen tables."
- The advice at L728-736 is right in kind. For someone not trained it lacks two lines that weigh
  more than "your own guess of the number": how many cases (one of anything gives no rate), and
  who checks the result other than its builder. It should say that a description was the right
  product for this sheet, and offer him sentences drafted from his whys to pick from.

## The sheet

- Task: answered as three readings. Stored: yes. Understood: partly (finding 15, third line).
  Built from: yes, nearly by construction. L504 "Keep git as the place of truth" can be acted on.
- "what it would look like": a page and a table. I did not open the page.
- "storing in different way than files": every stored shape was a file in pieces (`:part/of`), and
  every read made files again. No run grouped functions in another way, which his June line asks.
- "file → DB extraction": answered best, with a scale and numbers.
- "CRUD vs pure code in data": **answered least.** It stands on the session's reading, a rule of
  syntax and a sort by name; "smth I understand" is not taken up; finding 4.
- "optimise for building": nobody built in it; the trial is not in; finding 8.
- "generalisation": judged only; nothing that is not code was run, beyond markdown's round trip.

## What holds

- Numbers held against their files and found the same: all 16 cells of the table at L173-178; the
  15 cells of the identity table; the 16 of the change table; 27 of 28 cells of the other
  repositories; the proofs' counts; the three changes; the three cases (23, 43, 185; 6,100 and
  6,188); the second turn; the bytes by grain (1.6 MB, 8.2, 3.5, 86%); 37.5%; 57.3%, 35.4%, 895
  of 1,604; 7 files, 2 and 5; 29,816; 50, 46 and 42 of 50; 1,232 of 2,458; 67,858 and 25,386;
  258 and 70; 317, 255, 64,053 and 1,483.
- Quotes: the three lines of June, 2 December, 14 October, 27 November and the review page's
  question 11 are word for word. The four lines given as the model page's are there; the line on
  `:based-on` is in `src-store/softland/store/README.md:299`, about a stamp.
- "which you allowed", "which you let stand", "on your word" agree with the brief and `LOG.md:853`.
- The two-writer table, but for the cell in finding 9. Fixed and open are marked fairly.
- No `env.clj` or `.env` file is tracked at the subject (names only), so no import read one.

## Not tested

- The trial and every passage still marked PENDING. The page. The files under `runs/log/`.
- The program's source, the builders' notes and reports, and the briefs other than mine.
- The sort of the 119 by name (no file), "the runtime's fifteen", and 77.6% (no file).
- The other repositories beyond the builder's tables; the outside view's sources (no web).
- Of `src-store/README.md` I read the Decisions of 14 October, 25 November and 2 December, entry 5
  of 7 October, and a few lines of 6 October; of `PERMISSIONS.md` question 10 and section 9.
- What he said in chat: taken from the brief and the notebook.

<!-- The examiner's second read, handed back at 22:16 UTC on 5 December 2026.
     Saved by the session from the hand-back, word for word; the examiner
     wrote no file in the repository. It read REPORT.md as committed at
     7d68b2d. What the session did about each finding is in LOG.md, "The
     examiner's second read, and what was done about each". -->

# Second read of REPORT.md: findings

**What I read.** REPORT.md as committed at `7d68b2d`. That is the text of `5155a8a` plus lines 683-691, and the committed file is the same at `3c5d20b`. All REPORT line numbers below are that commit's. The working tree has been edited again since (turn times, a count by age, an unfinished marker "SLOWPROOF" in point 1 of the answer on building). I did not examine those edits.

Paths are relative to `/home/user/Softland/src/proposal/code-in-softland-2026-12-05/`, except those that begin with `src-store`, `test-store`, `src-command`, `src/proposal` or `.claude`, which are from `/home/user/Softland/`. "page" is `page/content.py`.

I changed no file in the repository and committed nothing. Three small scratch files of mine are in `/tmp/claude-0/s/224808294213/scratchpad/examiner/`.

**Three of the errors below began in my own first findings (3, 13 and 14).** I say so at each.

## Findings, most serious first

**1. "Yours" 2 goes against a decision, and hands him what is theirs** (question 4; mine in origin).
REPORT:1203-1216 and 149-151; page:575.
- The report says key names such as `:part/text` become "the form of a stored record, which the root page keeps for you" once a log is kept, and proposes a prefix.
- Decisions of 28 November, entry 1 (`src-store/README.md:1397-1414`): "A fact's key is an id: a readable keyword or a UUID". Its case: "you could define "priority" as a thing in your lane, with its own name and description, and use it as a key. Two people's "priority" would not clash, and renaming it touches no fact."
- It is built (`src-store/softland/store/act.clj:75, 237`; `src-store/MODEL.md:33`).
- So a key is a thing of the lane that uses it. That makes it theirs, by his decision and by the root page.
- "Kept for good" cannot be what makes a form his. The store forgets nothing, so every act anyone sends to the live depot is kept for good.
- What is his here is whether this study's log is kept, and that is "Yours" 1.
- This reading came from my finding 14 and my hostile case 1. I had not read the Decisions of 28 November.
- Right: move it to "Theirs". The default is keys as things of the lane with their names as facts; a prefix is the lesser means. REPORT:989-993 ("two entries ... went against") is then one short.
- Not sure: the root page does not define "the form of a stored record". My view is that it means the store's own forms (act, fact, the `softland.store` keys), because the 28 November case gives a lane its own keys.

**2. Trial: "finished" and "the build accepts them" say more than the check shows** (questions 2 and 7).
REPORT:77-78, 660-662, 697-698, 719-722; page:303, 348, 635-637.
- **A break the check cannot see.** In task 3 the store's agent renamed the keyword `:next-stamp` to `:following-stamp` in `test-store/softland/store/line_statements.clj`, "since a scan found no other reader of it" (`runs/trial/account-s.md:40-41`; `runs/trial/diffs/s-t3.diff`, from line 87).
  - The reader is outside the kept trees: `src/proposal/runtime-2026-11-21/store-piece-3/statements/src/piece3_statements/statements.clj:583, 609, 644` read `(:next-stamp resp)`.
  - The file's own docstring says the form is the judge's and that the namespace "changes none of them" (`line_statements.clj:1-8`, `:127`).
  - The file agent left the keyword alone for that reason (`runs/trial/account-f.md:51-52`).
  - The check was written not to count it (`runs/trial/check-t3.sh:9, 18`).
  - I read this; I did not run the judge. The report says only "also renamed a keyword that the file agent left alone".
  - This belongs to the arm: nothing found in the store was taken as nothing exists.
- **Unrun proofs.** Both agents changed proofs that the check never runs, and say so (`account-s.md:23-24, 36`; `account-f.md:22`).
- **Task 1 was not found "by a search of text over the store and by name" alone** (REPORT:720-722). The store agent's account: "the quick check on the untouched tree: its list of 51 lines was the best map of what depended on the number" (`account-s.md:8-9`).
  - That list is a search of the files by patterns that a builder made from reading every 255, 256 and 257 of the tree (`runs/trial/check-t1.sh:4-7, 54-87`).
  - The file agent had no check at all in that task. This is not under "What was not equal" (REPORT:700-717).
- Right: "passed the trial's check" for all six; name the break; name the check's list.

**3. Trial: "in the same time", the three ratios, and three verdicts on speed** (question 2).
REPORT:79-80, 678-679, 722-723, 974, 988-990, 1121; page:323, 506, 636.
- **The two clocks do not end at the same thing.** The file agent's 2,005 s ends at its own last END (1796504296). Its whole check for task 1 was asked in that second, waited 318 s, and ended at 1796504910 (`runs/trial/check-log.tsv` line 11; `measure-f.json`).
  - By the report's own rule at 660-662 (done when the whole check passes), the file agent was done 2,619 s after its start and the store's agent 1,969 s after its own.
  - "33 minutes each" is two numbers that happen to meet.
- **Each ratio compares unlike spans.**

  | ratio | store's agent | file agent | what differs |
  |---|---|---|---|
  | 1.4 | 1,000 s, with 465 s of whole check and waiting | 695 s, with no whole check | the whole check is in one span only |
  | 0.9 | 591 s | 653 s, from its second start | 183 s of its first start are left out; 0.7 with them |
  | 0.5 | 380 s | 788 s | for the last 315 s it was back on task 2 |

  The table's rows say most of this. The short answer, guess 13, the page's card and drafted sentence 1 give the ratios bare.
- **Verdicts on speed.** "It was not twice as slow, as the session had guessed" (722-723), "not held" (974), and "wrong about ... how much slower an agent is with the store alone" (988-990) come from the run that 81-82 says shows nothing about speed. The store's agent had the quieter machine, a working wrapper and the check's list. Right: the second part of guess 13 has no answer, as with guess 20.
- **"Both spent most of their time in ... the build's check"** (82-83, 730-732).
  - File agent: 650 of 2,005 s in the whole check (32%), plus its own proof runs in task 1, known only from its account ("about 10 minutes", `account-f.md:28`).
  - Store's agent: 909 of 1,971 s in the check (46%); 61% with the 293 s it waited behind the other's.
- **What holds against the kept files:** every cell of the table, 83 MB (82.7), 55 facts in 40 acts, 105 calls, 193 s.

**4. "With size taken out, no direction is shared" does not follow, and "most of that factor is size" was my error** (question 5; my finding 3).
REPORT:53-60, 457-464, 853-870, 1038-1044; LOG.md:1193-1199; page:111, 154, 373, 624-625.
- **Dividing by bytes is not taking size out.** It would be only if changes rose in proportion to bytes. In Softland's own rows they do not.
  - Functions under 200 bytes (106 on average) were changed 106 times for each 100.
  - Functions over 4,000 bytes (5,294 on average) were changed 657 times.
  - That is fifty times the size and six times the changes (my count over `runs/pass-e/sort.edn` and `runs/change-rate/changes.edn`).
  - "By byte" is "by part" times the ratio of the two average sizes, and nothing else (3.22 times 554/4,289 is 0.42). Its direction is set by which is larger.
- **Against functions of the same size, about two thirds of the factor is left.** Softland's 14 tables were changed 2.0 to 2.2 times as often as functions in the same size class, and 2.6 to 3.0 times for changes of code. I cut the classes three ways.
  - Limits: my join by path, kind and name reaches 77 of the 85 and 1,827 of the 2,079; four tables carry 48 of the 77.
  - In finding 3 I wrote "mostly size" from the figure for each 1,000 bytes. I had the climb with size in front of me and did not draw this.
- **clj-kondo's 0.4 is made by the same two tables as its 3.2.** "One shows the reverse" stands on it. `default-config` (12,065 bytes, 12 changes) and `clojure-core` (33,734 bytes, 9 changes) hold 46% of its tables' bytes (`runs/other-repos/clj-kondo/changes.tsv.gz`, `stock-bytes.edn`). A table changed nine times in 153 commits is a busy table.
- The other repositories cannot be held against size class from what is kept: no size for each part.
- "Byte for byte" also reads as bytes changed for each byte held. It is changes for each byte held.
- **A selective list at 862-866.** "Byte for byte that is not Softland's own" names sci 1.9, penpot 1.8 and clj-kondo 0.9. It leaves out next-jdbc 0.5, ring 0 and malli 0, and sci's 1.9 is three changes. "Elsewhere none to half as often" leaves out next-jdbc's 0.75. `python3 -I runs/other-repos/by_byte.py` prints all of them.
- Nothing is hidden about the missing guess: 853-854 and the script say it.
- Right: give "by part", and "against functions of the same size" where it can be counted. Call "by byte" a division. No general sentence either way from four repositories.

**5. The count of rows: two of its three headline numbers could not have come out otherwise** (question 3).
REPORT:61-66, 107-110, 485-509, 578-591, 982, 1007-1008; page:112, 206, 626-628.
- 129 of 140, 65 and 69 of 75, and 54 of 64 are right against `runs/row-changes/tables.md`.
- **129 of 140 is fixed by the rule.** A row is a top-level entry, and anything that changes inside it at any depth makes it "a row changed" (`src/x1/b7/row_changes.clj:71-80, 110-142`). A change to a written-out collection is then a change of rows unless its outer kind changes or the set of key names changes. "What is done to declared data is done to its rows" is of the report's own "fixed" kind.
- **65 and 69 of 75 are fixed by the sort.** A value is data "with no symbol and no call" (REPORT:434-435), so its rows after a change are plain by definition.
  - Only the 54 of 64, and the 8 plain among the tables, were open.
  - The first part of guess 21 was nearly settled before the run: 75 of the 140 were known to be to values.
- **"Fields changed 5 times ... so a tool made for these rows would have lasted" (586-588) is not shown.** The program says "fields" only when every row is a map and the set of key names over all rows changes (`row_changes.clj:84-93, 160-171`). It cannot see a change in the form of a field.
  - Commit `3ea0316f` changed every argument in 11 rows of `commands` from a string to a call (`"e"` to `(value "e")`), with the code that reads the table (`src-command/softland/command/main.clj` in that commit). It is counted as "rows, code".
  - Commit `71881418` put one flag on ten rows at once.
  - So 5 is a floor.
- **"Three verbs on rows would have covered nine in ten" (107-108)** holds only if a verb may write code into a row; 56 of the 129 are such. With plain rows it is 78 of 140, which is the number drafted sentence 2 uses. 70 of the 129 touch more than one row.
- 116 of the 140 are in `src-store`, across 34 definitions and 46 commits (`runs/row-changes/rows.edn`).
- **Does the count measure what the paragraph says?** It measures the syntax of changes to literals. The paragraph says itself that it cannot say what he understands. The two "so" sentences should go. The report's own second case shows why plain rows are not enough for "can be CRUD": one plain fact of `store-keys` changed who may write a setting (567-569).
- Guess 21 was committed (`c09749a`, 21:23:52) ten seconds before the result files were written (21:24:02). "Before" holds.

**6. Research kind 3: "it predicts no direction and no size" is wrong, and it is mine** (question 6; my finding 13).
REPORT:1058-1060; page:535.
- The outside view: "What I expect: fewer false stops at the finer grain (row 16's third ...), and no fewer misses ... Either half failing would surprise" (`runs/related-work/VIEW.md:170-173`). Its claim: "removes X of the needless redoing at an equal rate of joint passes" (243-245).
- That is a direction, and a sentence that could fail. Only the size is open.
- I wrote "no direction or size is predicted" (`runs/examiner/FINDINGS.md:195`), and the report took it. What stands of my point: the arms mix two kinds of check, and X has no number.
- **"It speaks against a large effect" (1072-1077; page:535) is drawn from one merge**, against the report's own line at 1109-1110 ("one of anything gives no rate").
- **The units are mixed.** 9, 7 and 2 are files inside one pair of sides, and a check stops a pair. That one pair is stopped by the file check and by the part check alike: 1 of 1.
- The judgment "none" still stands.

**7. The four drafted sentences** (question 6). REPORT:1113-1136; page:551-559.
- **Sentence 4 is not a candidate.**
  - Its drafter already holds it false (1134-1136), which fails the first of the six lines ("one sentence that you believe").
  - Its second half is already false by tonight's run. Case 5 is two parts of one file (`runs/two-writers/RESULT.md:1, 123, 188`): a file check stops it, a part check lets it through, and the build is broken.
  - "7 of 9 would still stop" counts files of one pair; the sentence counts pairs.
- **Sentence 2 is decided by his list, not by the run.** For plain values it holds by definition (finding 5). For tables it fails (8 of 64 plain). "Against: the same count for functions" cannot be made, since a function has no rows.
- **Sentence 3 is a target for something not built.** It can be met by choosing the checks.
  - Its "runs only the checks that reach that part (who uses a thing is a read already)" (771-775) stands on the uses as stored facts.
  - "Theirs" 3 calls those a cache to be examined before anyone builds on it (1364-1370), and they gave a wrong answer for 7 functions (355-359).
- **Sentence 1 can fail**, once "as often" has a margin, "the time" has a clock and an end (finding 3), and "finishes" means more than the trial's check (finding 2). It tests the bench's command line as much as the store.
- None of the four has "what you would do differently" or "who checks". Only the first has a number of cases.

**8. "7 is C4" and "which is your layer" put a third job on one word** (question 4).
REPORT:925-926, 1267-1270; page:577.
- C4 on the open page is "Groups smaller than a lane" as a boundary for who may see, and what a writer holds over her own act (`src/proposal/OPEN-FOR-SID.md:314-326`).
- The report's lack 7 is several acts taken or refused together. Its "as of" wants a place where a read may stand between whole groups.
- That is three jobs: who may see, what is taken whole, where a read stands. The root page asks to keep such jobs apart ("write ordering vs. read grouping").
- The root page says "layer" is "a group of acts of any size". "Taken whole" is narrower than his word.
- Right: a plain term for lack 7 (several acts taken whole; the standard word is a transaction). Say that it is not on the open page. Leave "layer" and C4 out.

**9. "Theirs" 1: "a setting of the lane" is the store's word for another thing** (question 4).
REPORT:1315-1316; page:587.
- A lane's settings are three facts that only an owner may write (REPORT:515-517; `src-store/README.md:1694-1696`).
- If the rule of identity is to be a fourth setting, it is a rule of a gate: his, and held by the freeze.
- If it is a fact that tools agree to read, it is theirs and needs another word. The text does not say which.
- My hostile case stopped one step short. A lane is read through the lanes it builds on, so a lane over someone else's base cannot choose alone. The rule belongs to all the lanes that are read as one.

**10. Two writers: still under two heads, and one "as you said" too wide** (question 4; my finding 2).
- REPORT:1217-1258 has it under "Yours" as "your direction, and no design".
- REPORT:1394-1395 has it under "Decided already" as "Two writers of one thing are raised, and the group or lane decides". Those are the words of the "Stands as" line, which 1226-1227 calls a session's reading. His sentence is about "permission conflict or permission leading to conflict".
- REPORT:1255-1256: "Which grain raises, and what is done about a raised one, is theirs, as you said". He said the second. The first follows from the cut being theirs, and is the session's.
- For "Yours" 1 (1183-1187): his own answer on A5 is not shown. "what is pending on a5 that might require later on to fix it i would rather do it now" (`src-store/README.md:1705-1707`). It leans the way of the report's position, and he should see it beside the pick.

**11. "Most of a turn is the build" against the report's own 45, 50 and 72%** (my finding 8).
REPORT:650-651 and 765-766, against 613-614; page:357. The proof and its JVM were under half of the first turn and half of the second. The uncommitted text gives 44 to 49% on a quiet machine, and the sentence at 650 still stands there.

**12. The page** (question 7).
- page:72 "Names and uses are exact where a tool exists" and page:428 "exact where a tool knows the language". The report now says "as good as the tool" and gives the 7 functions (352-359).
- page:620-622 "Half of the changes to a function here are changes of its words", with no word of the one merge. REPORT:861 says "half" too, while 1353-1356 gives a third without three commits and a quarter of all changes in December.
- The page carries findings 1 to 9 at the lines given.

**13. Small things.**
- **"14 facts in 9 acts"** (415-416, 1321-1322; page:335) is described as the function's text and name and each using part's text. That is 10. The other 4 are the bench's fault: kind and name written again for two markdown sections (`runs/trial/bench-log.edn`, the nine `set-part` lines of t3: 3, 1, 2, 1, 3, 1, 1, 1, 1). Likewise 10 of task 1's 37.
- **A second fault of the bench is not in the report.** The store agent's task 1 took the last newline off `src-store/softland/store/README.md` (`runs/trial/diffs/s-t1.diff:111-113`).
- **"Read 83 MB ... to change a few kilobytes"** (724-726): it also wrote 252 KB (`bench-log-summary.txt`: 193,298 + 23,050 + 35,523 bytes), since each write sends a whole part.
- **The file agent's tool calls and characters for tasks 2 and 3 (671-672) are not clean.** `runs/trial/measure.py:66-78` moves to a task at each START and to "between" at each END. After task 3's END the rest of task 2 fell under "between" (4 Bash calls), and task 3's work after task 2's second START fell under task 2.
- **"A script over its transcript confirms that it opened no file of the code"** (659-660): neither the transcript nor what `opened.py` printed is kept. 683-691 says so for the measures only.
- **465-467**: "9.7% of the forms and takes 11.4% of the changes". 11.4% is of 5,663 events, with parts added and removed. Every other "changes" in the passage is of the 2,799 changed (10.6%).
- **909**: "the 70 accepted" reads as 70 of 258 accepted. All 258 were accepted (LOG.md:1154-1155); 70 is those up to that commit's stamp (`runs/pass-c/RESULT.md:65-67`).
- **1007-1008** lists "what a change is made of" among the counts that could have failed: see finding 5.

## The sixteen first findings

| status | which |
|---|---|
| answered | 1 (his own line on A5 is missing: finding 10), 5, 6, 9, 10, 11, 12 (one number: finding 13), 15 (the page keeps "exact": finding 12), 16 |
| answered, with something left | 2 (finding 10); 4 (the false sentence is gone, "three verbs ... nine in ten" is new: finding 5); 7 (the lane is right, the same slip returns at "your layer": finding 8); 8 (numbers right, "most" stays: finding 11) |
| answered by a new error | 3 (finding 4; mine); 13 (finding 6; mine in part); 14 (findings 1, 8 and 9; the first is mine) |

## What holds

- **Quotes.** The quotes under "What is yours to decide" are word for word: 2 December entries 1 and 6; 27 November question 10, whole; 14 October; 7 October entry 5; the review page's question 11; C3's "a design not made yet".
- **The fifteen lacks.** They add up as said (5, 2, 6, 2).
- **By byte.** Both `by_byte.py` scripts print the report's numbers.
- **The diffs.** The second task's two diffs are the same line for line; the files changed are 9/9, 2/2 and 5/6.

## What I did not check

- **The uncommitted edits**: the turn times on a quiet machine, the count by age, the new text of point 1. One remark only: the count by age reuses the division by bytes ("with size taken out as well it is 1.1"), so finding 4 reaches it.
- **The built page**: `page/index.html`, `page/build.py`, `page/data.json`. I read `content.py` only.
- **`src/x1/stock_bytes.clj`.**
- **The row count's inner working**: the twelve changes that the builder read by hand, and whether the program pairs rows rightly beyond the two commits I opened.
- **The trial's other files**: the transcripts (not kept), `bench-log-first-try.edn`, `account-s-first-try.md`, and `BENCH-READY.md` beyond a search.
- **Anything that needs a JVM**: whether either task 1 tree passes the module's proof, and the judge against the store agent's third tree. That break is read, not run.
- **`RERUN.md`** beyond finding its new section.
- **Pass C's acts**: the archive and its SHA-256 file. I saw only that the three indexes are tracked and that the whole acts are not.
- **The other repositories against size class**: no size for each part is kept.
- **A second pass over old ground**: numbers that held in my first read were not held again, and LOG.md before 21:22 was not read again.

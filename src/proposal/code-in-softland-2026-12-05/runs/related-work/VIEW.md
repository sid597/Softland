# Where this experiment sits in what is already known

Written 5 December 2026, 19:52 to 20:10 UTC, by an outside reader (a model) with no part in the build. Read here: `PROTOCOL.md`,
`briefs/additions-1.md`, `builder-3.md`, `builder-4.md`, `src-store/MODEL.md`,
the root `README.md`, and the results that existed at 20:03 UTC: pass A, pass
B, pass E part 1, the cutter, relations, cut C, change-rate. Pass C, pass D and
the two writers were unfinished: I saw their logs and builder 3's notes up to
20:01 (its git control: cases 1, 4, 5 merged; 2, 3, 6 stopped). I did not read
`LOG.md`, so the orchestrator's guesses for the added runs are unknown to me.
Two lines of store source were read to check one claim (`gate/stamp.clj`,
`door/declaration.clj`, on `:based-on`).

**How sources are marked.** No page could be opened tonight. The fetch tool
could not resolve six hosts (unison-lang.org, blog.datomic.com,
homes.cs.washington.edu, arxiv.org, en.wikipedia.org, github.com), and curl
through the session's proxy got 403 for arxiv.org and en.wikipedia.org. Web
search worked. So **no source below is "read tonight"**. The marks:

- **S**: a web search tonight gave a summary of the result pages that says
  this. The address is the result's. I did not open the page, and a summary
  can be wrong. Quoted words are as the summary gave them.
- **R-h, R-m, R-l**: recalled, with high, middling or low confidence.

## 1. What exists already

| Work | Years | Keeps code as | Rule of identity | History; two writers | What was reported; what became of it | Source | Mark |
|---|---|---|---|---|---|---|---|
| 1. Smalltalk-80 image, change sets | 1980– | live objects in an image | class and selector (a name) | a log of changes; file-outs, no merge | the system runs from what it stores; teams needed rows 3 and 4 | none | R-h |
| 2. PIE, "A layered approach to software design" (Xerox PARC) | 1980–81 | nodes and links in a network database inside Smalltalk | node ids; attributes asserted in layers | "links are asserted in layers and retrieved with respect to a sequence of layers termed a context"; an alternative design is a layer that dominates another | a research prototype; layers "similar to delta files"; not carried into the released Smalltalk | ijcai.org/Proceedings/81-2/Papers/063.pdf; bitsavers CSL-80-5 | S; fate R-m |
| 3. Orwell, then ENVY/Developer; VisualAge | 1988– | a shared library of classes and methods; methods are "the smallest unit of source code that the library maintains" | a name, with an edition made at each save | editions, versions, releases; each component has an owner in place of a checkout | a decade of industrial use; VisualAge for Java was built on it; Eclipse (2001) went back to files; it lives on in VA Smalltalk | instantiations.com/vast-support/documentation/1002/sg/stug79.html; paulhammant.com/2017/09/01/smalltalk-envy | S; Eclipse R-h |
| 4. Monticello; FileTree; Tonel (Squeak, Pharo) | 2002; 2012; 2017 | a snapshot of definitions; then one file per method in git; then one file per class | a name | three-way merge at the grain of a definition; a conflict is one method or the other | FileTree was left for Tonel: too many small files, long paths; a method's history was given up to git | lists.squeakfoundation.org/pipermail/squeak-dev/2006-January/100005.html; github.com/pharo-vcs/tonel | S |
| 5. COOP/Orm; Stellation (IBM); Molhado, MolhadoRef | 1993; 2000–c.2004; 2002–08 | fine-grained artifacts in a repository, put together again as "virtual source files" | Molhado: "unique, persistent IDs", the name an attribute | versions of structure; MolhadoRef merges with knowledge of refactorings | FSE 2002: "fine granularity by itself is not sufficient"; research systems, with no adoption that I know of | people.computing.clemson.edu/~johnmc/courses/cpsc950/p99-chucarroll.pdf; cs.mcgill.ca/~martin/etx2006/papers/23.pdf | S; fate R-m |
| 6. JetBrains MPS | 2003– | tree nodes in models (XML files, kept in git) | a node id | a merge driver at the grain of a node; "id conflicts" are resolved by hand; delete and retype makes a new id | in industrial use for small languages; projectional editing stayed a niche | jetbrains.com/help/mps/resolving-conflicts.html | S |
| 7. codeq, on Datomic | 2012 | git's objects, then definitions ("codeqs") found by a language analyzer | I recall: the hash of the segment's text, names apart | git's history imported whole; read-only | its README: Clojure's whole history in "about 10 minutes"; dormant since about 2013; never a place of truth | github.com/Datomic/codeq | S; identity R-m |
| 8. Unison | public since 2019 (R-m); 1.0 on 25 Nov 2025 | typed definitions in a codebase database, not files | the hash of the syntax tree; names "are just metadata" | definitions never change; namespaces branch and merge | no builds, free renames, no dependency conflicts; a server for agents (MCP) ships with it; its own implementation is Haskell in git | unison-lang.org/docs/the-big-idea; unison-lang.org/unison-1-0 | S; last clause R-h |
| 9. Eve | 2014–18 | records and blocks of rules in a database | not found | not found | wound down in January 2018 | groups.google.com/g/eve-talk/c/YFguOGkNrBo | S |
| 10. Dark, now Darklang | 2017– | code held by the hosted service, edited by structure | not found | not found | 2025: the company was shut ("an 8 year old product with no traction") and sold to its employees; the new Darklang drops its own editor for files and a language server | blog.darklang.com/goodbye-dark-inc-welcome-darklang-inc; simonwillison.net/2025/Jun/16/paul-biggar | S |
| 11. Hazel; Grove (POPL 2025) | 2017–; 2025 | a graph of vertices and edges, each with an id | ids of vertices and edges | all edits commute; no three-way merge; a conflict is a state that is kept and still typed | a calculus with machine-checked proofs, not a deployed system | popl25.sigplan.org/details/POPL-2025-popl-research-papers/73 | S |
| 12. Kythe; Glean; CodeQL | 2014–; open since 2021; at GitHub since 2019 | facts derived from files; the files stay the truth | Kythe: a VName | Glean: an incremental database "stacks on top of" a base and hides the units that changed | daily use at Google, Meta, GitHub; read-only | kythe.io/docs/kythe-storage.html; glean.software/blog/incremental | S; CodeQL R-h |
| 13. Fossil; Irmin; Dolt | 2006–; 2013–; 2019– | Fossil: files in one SQLite file. Irmin: values with a merge that the user gives. Dolt: rows of SQL | a content hash | Dolt merges cell by cell: a conflict only where both sides set one cell | Fossil has kept its own source since 2007 | fossil-scm.org/home/doc/tip/www/selfhost.wiki; dolthub.com/blog/2020-07-15-three-way-merge | S |
| 14. Historage; FinerGit; CodeShovel | 2011; 2020; 2021 | git itself at the grain of a method (a file per method; a token per line) | a name, followed by a matcher | git's | FinerGit: F-measure 84.52% against Historage's 70.23%, on 182 Java projects; CodeShovel: whole and correct histories for about 90% of methods, by its authors' check | arxiv.org/abs/2003.05336; cs.ubc.ca/~rtholmes/papers/icse_2021_grund.pdf | S |
| 15. git; Jujutsu (jj) | 2005; 2019– | files | git: content, and a rename is guessed at read. jj: a change id that stays across rewrites, beside the commit's hash | jj writes a conflict into the commit and goes on | jj's change id is becoming a header of git commits | github.com/martinvonz/jj/blob/main/docs/glossary.md | S; git R-h |
| 16. Semistructured and structured merge | 2011– | files | a name within the tree | the tree above a method, lines inside it | FSE 2011, 24 projects, 180 merges: about a third fewer conflicts (the summary: 35% for semistructured joined with line merge; I recall 34% in 60% of the merges, R-m); renames add conflicts. OOPSLA 2017: fewer false conflicts, "no evidence" of fewer missed ones. IntelliMerge 2019, 1,070 merges: 58.90% fewer than git, 11.84% fewer than jFSTMerge; a later run on 2,001 merges found more conflicting lines in 30% | se.cs.uni-saarland.de/publications/docs/FSE2011.pdf; 2017.splashcon.org/event/splash-2017-oopsla-evaluating-and-improving-semistructured-merge; arxiv.org/abs/2112.10370 | S |
| 17. Where the conflicts fall | 2018 | files | — | — | 70,047 merges of 123 Java projects: 84.57% of the conflicts that semistructured merge leaves are two edits of "the same or consecutive lines of the same method" | doi.org/10.1007/s10664-017-9586-1 | S |
| 18. Conflicts that only a build or a test finds | 2011–23 | files | — | — | Crystal, 9 systems, 3.4M lines: conflicts are "higher order" 33% of the time. Cassandra, 4 projects: 7.6–19.3% of merges conflict as text, 2.1–14.7% of clean merges fail the build, 5.6–35% of those that build fail tests. 117,218 merges of 208 Java projects: 15,886 textual, 79 build, 33 test conflicts found. 451 projects: most build conflicts are "missing declarations removed or renamed by one developer but referenced by another" | cs.washington.edu/homes/brun/pubs/pubs/Brun13tse.pdf; neverworkintheory.org/2014/04/25/cassandra-proactive-conflict-minimization-through-optimized-task-scheduling.html; people.cs.vt.edu/~gulzar/assets/pdf/tosem22_merge.pdf | S |
| 19. Darcs; Pijul; "A categorical theory of patches" | 2003; 2015–; 2013 | lines | — | a merge is a pushout; where there is none, the conflict is itself a state | small use | arxiv.org/abs/1311.3903; pijul.org/manual/why_pijul | S |
| 20. A move in a replicated tree; CodeCRDT | 2021; 2025 | — | ids of nodes | a move that cannot make a cycle; agents writing one shared replicated document | CodeCRDT, 600 trials: every run converges, no merge fails, and by inspection 5–10% hold semantic conflicts | martin.kleppmann.com/papers/move-op.pdf; arxiv.org/abs/2510.18893 | S |
| 21. Worlds; Changeboxes | 2011; 2007 | state, or change, as a scope in a running system | — | a child world is sprouted and committed to its parent; I recall that the commit fails when what the child read has changed | research prototypes | link.springer.com/doi/10.1007/978-3-642-22655-7_9; scg.unibe.ch/archive/masters/Zumk07a.pdf | S; the check R-m |
| 22. Optimistic concurrency; snapshot isolation; write skew | 1981; 1995 | — | — | the first to commit at one item wins; two writers who read one thing and write two different items both pass | textbook | none | R-h |
| 23. Model-driven engineering in industry | 2011–14 | a model, and code made from it | — | — | 450 answers, 22 interviews (an author's draft): "code generation doesn't drive MDE"; it works from below, with small languages of one's own | infoq.com/articles/the-state-of-practice-in-model-driven-engineering | S |
| 24. Configuration as data | 2015 | — | — | — | Facebook: configuration compiled from source and changed thousands of times a day. "Too many knobs": 6.1–16.7% of parameters are set by most users, up to 54.1% by hardly anyone | blog.acolyer.org/2015/10/16/holistic-configuration-management-at-facebook; cs.unibg.it/esecfse_proceedings/fse15/p307-xu.pdf | S |
| 25. What changes are | 2007–11 | — | — | — | up to 15.5% of a system's method updates are non-essential (7 Java systems, 24,000 change sets); 97% of comment changes come in the revision of their code | cs.mcgill.ca/~martin/papers/icse2011.pdf | S |
| 26. Inner-platform effect; round-trip engineering; the generation gap | 2006; 1990s– | — | — | — | essays and patterns, not measurements | none | R-h |
| 27. A system made from itself: Squeak; a compiler's three stages | 1997; — | Squeak's machine is written in Smalltalk and made into C from the image | — | — | a compiler built by itself twice must give the same output twice | none | R-h |
| 28. Teams of agents on one git repository | 2026 | files | — | Anthropic: 16 agents; a lock is a text file in `current_tasks/`; "merge conflicts are frequent". Cursor: with locks, 20 agents did the work of 2 or 3; then writes that fail if the state moved; then planners and workers | about 2,000 sessions and $20,000 for a C compiler of 100,000 lines; hundreds of agents and over a million lines | anthropic.com/engineering/building-c-compiler; cursor.com/blog/scaling-agents; zenml.io/llmops-database/scaling-multi-agent-autonomous-coding-systems | S, second hand |
| 29. CooperBench; SyncMind | 2026; 2025 | files | — | — | two agents, two features, one repository: success about 30% lower than one agent doing both; talking cuts merge conflicts, not failures. 24,332 out-of-sync cases: recovery from 3.33% to 28.18% by model | arxiv.org/abs/2601.13295; proceedings.mlr.press/v267/guo25l.html | S |
| 30. Concurrency control for agents: STORM; CoAgent; Claim Plane; a position paper at ICML 2026 | 2026 | files | — | STORM: "writes are accepted only if the agent's observed files remain unchanged". CoAgent: no abort; the agent judges whether the other write breaks its plan. Claim Plane: intents admitted before a write | STORM on Commit0-Lite: 82.5% against 63.8% with worktrees and 66.4% for one agent (macro pass rate). CoAgent: within 5% of serial correctness at 1.4 times the speed | arxiv.org/abs/2605.20563; arxiv.org/abs/2606.15376; arxiv.org/abs/2607.21909; arxiv.org/abs/2608.18092 | S |
| 31. Agents' pull requests | 2026 | files | — | git | 33,596 pull requests in 2,807 repositories; merges replayed for 747 pairs open at one time: textual conflict in 41.7% across agents and 19.8% within one; nearly 42% of conflicts are modify/delete or add/add | arxiv.org/abs/2607.04697; arxiv.org/abs/2604.03551 | S |
| 32. What an agent read: Agent Trace; DeltaDB (Zed) | 2026 | — | DeltaDB: each operation "gets a stable identity" | a trace record ties ranges of code to the conversation; DeltaDB keeps every operation | a draft specification (0.1.0); a product in beta | github.com/cursor/agent-trace; zed.dev/blog/introducing-deltadb | S |
| 33. Redo when what was read has changed | 2018; 2023 | — | — | — | "Build systems à la carte": a result stands while the hashes of what it read are unchanged. CodePlan: a may-impact analysis carries an edit on; 5 of 7 repositories pass against 0 | microsoft.com/en-us/research/uploads/prod/2018/03/build-systems-a-la-carte.pdf; arxiv.org/abs/2309.12499 | S |
| 34. Graphs of code for an agent's retrieval: Aider's repository map; RepoGraph; CodexGraph | 2023–25 | files, with a graph of definitions and uses made beside them | a name | — | better finding of what to read; the graph is made again from the files, never written to | none; not searched tonight | R-m |
| 35. Merge queues: bors; Zuul; SubmitQueue (EuroSys 2019); GitHub's | 2013– | files | a commit | each change is tested on top of those ahead of it: writers are put in one line at the grain of a commit | standard practice at scale | none; not searched tonight | R-m |

What the table says, part by part:

- **Code in a database at the grain of a definition** has been built in every
  decade since 1980, and for Clojure in 2012 (row 7). The ones that kept
  outside tools went back to files, or to larger ones (rows 3, 4, 10); the
  ones that lasted own their whole world, editor included (Smalltalk, MPS,
  Unison). The reasons given are about the tools that speak files: git and
  the file system in row 4, existing editors in row 10; for row 3 it is my
  recall (R-m). Row 5 says the same from the other side: fine grain needs a
  way back to file-like views, which is this experiment's "tree brought out".
- **Reads through a list of lanes** are PIE's layers and contexts (row 2),
  and Glean's stacked databases (row 12). `:replaces` is a compare-and-set at
  one place (row 22). `:based-on` is a read set of up to 1,024 facts that the
  store keeps and that no gate judges ("No gate reads the stamps in an act's
  `:based-on`", `src-store/softland/store/gate/stamp.clj`).
- **Identity** has three known rules, each with a known way to fail. A name:
  a rename is a death and a birth, and history is mended by a matcher at read
  (rows 14, 15). An id of its own: it survives a rename, and fails on delete
  and retype, on copies, on a split (row 6); and it needs every writer to
  carry it. A writer that sends text carries none, so the id comes from a
  matcher at write, and its guess is then kept for good. Arm K is that: arm N
  with row 14's matcher run once and frozen. Content: a thing is a value and
  has no place, so all change moves into a layer of names (row 8, git's refs).
- **History replayed at the grain of a definition:** rows 7 and 14.
- **Two writers:** finer grain removes about a third of textual conflicts
  (row 16); most of what is left is two edits inside one definition (row 17);
  and the conflicts that no merge sees are mostly one side removing or
  renaming what the other side uses (row 18). Rows 11, 15 and 19 keep a
  conflict as a state, which `MODEL.md` lists under "Not decided".
- **A model with code made from it:** the reported gain is in the
  architecture that the model makes explicit, not in the generated code (row
  23). I found no measurement of how much of a codebase is data in the form
  of code, and none of where its changes go by such a class.
- **A system built from a copy that it stores:** Smalltalk runs from the
  stored objects; Fossil and git store their source as bytes. Tonight is the
  second kind.
- **Agents as writers:** at least ten papers, a few products and one draft
  specification in 2026 alone (rows 28 to 32, and the titles under "What I
  could not check"). Nearly all work at the grain of a file. The nearest
  to this store are STORM (a write checked against what was read, by file),
  CoAgent, and Unison's server for agents. One commercial tool (Collide MCP)
  says it tracks symbols; I found no evaluation of it.

## 2. What tonight's runs repeat

| Measurement or guess | Standing | Why |
|---|---|---|
| Pass B: cut B comes back byte for byte (3,551 of 3,551) | by construction | A cut that tiles text, in a store that gives values back unchanged. The result page says so itself. |
| Guess 2: the reader reads 98% | a fact about one library | The five misses are rewrite-clj 1.1.47 against Clojure 1.12's syntax, and one bad keyword. |
| Pass A, cut A: what fits in one value | arithmetic on one number | 65,536 bytes. Row 4 is the same trade met from the other end. |
| Guess 3: arms N and K within 10% without a move; a move costs N over 20 times K | by construction | With the path inside the id, a move ends and bears every part. It is why rows 5, 6 and 15 have ids of their own. |
| Arm K's matcher | repeats row 14; not validated here | No ground truth is kept, so its counts of "changed" and "born" rest on unchecked matches. |
| Pass C: the median commit; a commit over one act | one repository; arithmetic | Half a commit is seen because an act holds 256 facts and nothing joins two acts. |
| Pass C: a past tree by folding the acts | by construction | A log folded gives a past state. Datomic has read "as of" since 2012 (R-h). |
| Arm H: past trees by reads alone; a function is a value and never a place | by construction; rows 8, 14, 15 | Unchanging content and one head is git. H hashes text and not meaning, so it is weaker than row 8. |
| Arm H: a read before each write | about the store | It has no "write unless there". Worth knowing inside the project. |
| Pass D step 1; Addition 2, the second turn | by construction, given pass B | Equal bytes give equal proofs. A compiler's second and third stage can differ because a compiler changes what it reads; the store changes nothing. It can fail only if "kept" is not all that the runtime needs. |
| Guess 4: a turn under 15 s, 80% of it JVM and proof | known in kind; the number is local | The loop goes out to files, so the store is not in it. Timed on a shared machine. |
| Pass D: undo in a lane that covers | follows from `MODEL.md`, step 11 | A retract hides the base as well: the "whiteout" of overlay file systems (R-h). The page names no act that uncovers. |
| Pass E, guess 5: 10.3% values and tables | one repository; no prior found | Not surprising. Docstrings at 35.4% of bytes are this repository's own rule. |
| Pass E: the three cases | row 23 in small | Code made from complete facts equals the original as forms. What stays code is the maker. A limit as a fact is row 24. |
| Cut C, guess 6: 62% of edges point outside | known in kind | Most calls in any program go to the language's library. |
| Cut C: `declare` and `defn` as two things | row 12 | Kythe has an edge from a declaration to its definition for this (R-m). |
| Guess 7: 70% of the program knows no format | about the program | It measures how the experiment's own code was written. |
| Two writers, six cases | follows from `MODEL.md`, step 7, and row 22 | See below. |
| Change-rate (builder 4), by class | not known beforehand; no prior found | The one new number. Two months, one repository, 14 tables. |
| Change-rate, section 8: the changed parts are 0.375 of their files' bytes in the median commit | a floor; known in kind | A writer reads more than it changes: its callers, and what it uses (rows 33, 34). |

The six cases can be filled in from the model page before a run. What
follows is my filling, written at 20:05 UTC with no table of builder 3's to
see: hold it against that table. Cases 1 and 4 are different places: both
taken. Case 2 where the shared lane holds the place: the second is refused
(the first to commit wins). Case 2 where it does
not, and case 6: the last wins with no word, which is a lost update. Case 2
with a lane each: the nearer lane wins, and the answer turns with the
reader's order. Case 3: both taken, and two parts hold one order number (the
case that list CRDTs meet with dense keys and a tie-break). Case 5: both
taken, in git too, and the build breaks: write skew, and row 18's most common
build conflict. An act in the shared lane that names the base's fact in
`:replaces`: refused. If the table agrees, the runs show that the store does
what its page says: a check of conformance, worth having, and not a finding
about code. Where the table differs, that cell is the finding.

Presented as findings, the rows marked "by construction" would be naive. The
README's sentence, "without getting into git merge deadlocks", holds tonight
in the way of row 20: nothing stops, and some of what is taken is wrong.
What the night does give, and what I would lead with, is the list of what the
store's floor lacks for this use: a write unless there, a read as of a stamp,
an uncover, a replace of a base's fact, any check of `:based-on`, a read of
"what nothing points at", a read of "the places that two lanes both hold".
The first, second and sixth are from tonight's pages; the others I draw from
the model page and the source line, and no run of tonight's had shown them
when I wrote.

## 3. What is still open

Strictly, four. For each I looked and found no answer; I did not read the
papers of rows 28 to 32 whole, so "open" means "not found tonight".

**A. Does the grain of the read check matter for agents?** Row 30 checks a
write against the files that the agent read. Nobody, that I found, has varied
the grain. Measured: on one set of two-agent tasks, the writes refused that
would have passed the joint tests (false stops), the writes taken that fail
them (misses), and the tokens spent on redoing, with the check at the file,
at the definition, and at the definition with the definitions that it uses.
Control: worktrees with a merge at the end, and the file check, same model
and seeds. What I expect: fewer false stops at the finer grain (row 16's
third; row 31's add/add conflicts, two writers adding to one file as in case
3), and no fewer misses, since rows 17 and 18 put those across definitions.
Either half failing would surprise. In the way: the store does not check
`:based-on` today; such a check is a rule of the store, or it lives in the
harness.

**B. Is what an agent read a good signal for what must be redone?** Row 33's
rule, put on agents' work. Measured: over many acts with their recorded
reads, of the times a read definition later changed, how often the written
code had to change (a test fails, or two raters say so). Control: the same
with the static "uses" edges of cut C in place of the recorded reads, and
with the file. What I expect: the static edges are the sharper signal and
the recorded reads the wider one. Either winning on both counts would
surprise: if the edges do, recording reads buys nothing. In the way: no read
gives `:based-on` back from a fact; it needs months of real acts, or a
benchmark's runs with reads logged.

**C. Does seeing another writer's unfinished lane help?** A read through
"mine, theirs, base" shows a peer's work with no merge, which worktrees
cannot. Measured: joint success on row 29's tasks with the peer's lane out of
the stack, in it, and in it with a live read. Control: out. Row 29 says that
talking cut merge conflicts and not failures, so the likely answer is "no
help"; a gain would surprise. This is the weakest of the four.

**D. Where do changes go, by class of definition, across repositories?**
Builder 4 found tables changing at three to five times the rate of
computation for each part, and values at the rate of computation; the tables
are 14. Measured: the same counts over a hundred or more Clojure
repositories, with the rule checked by hand. Control: parts matched for the
age and size of their file. What I expect: the factor falls toward one in
mature repositories, since tonight's tables are the shapes of a store that
was being settled. A factor of three or more that holds there would
surprise, and would say that data-shaped definitions are where the work is.

Not open, though they may look so: the matcher's accuracy on Clojure (row 14
done again in one more language); what a commit is in facts (tangled commits
are known, R-m); the three cases of pass E (row 23).

## 4. What research could come of it

**From tonight's runs as they are: none.** One repository, one night, one
run for each cell, and most results by construction. The honest name is the
next one.

**An engineering spike, with its worth inside the project: yes.** The list
at the end of section 2 is the result. It costs nothing more.

**An experience report or essay with a working system: not yet.** The claim
would be what it took, and what broke, when a system built by one person and
many agents kept its own source in its own permissioned log of facts. It
needs the store to be the place of truth for real work for two or three
months, and the tree out of the store to be what runs. A round trip of one
night does not carry it: rows 1, 3 and 8 ran from their stores for years.
Cost: eight to twelve weeks of that use, then two or three of writing; no
runs beyond the project's own. Threats: one team, one system; a reader who knows
rows 2, 3 and 8 asks what is new, and the answer has to be agents,
permissions and lanes, with the failures told. Where: Onward! Essays, the
journal `<Programming>`, the LIVE and PX workshops.

**A measurement over many repositories (question D): possible, cheap,
modest.** Claim: the share of definitions that are written-out data, and
their share of changes, over N Clojure repositories. Smallest study: 100 to
200 public repositories; the cutter, the sort and builder 4's counter as they
are; 300 forms sorted by two raters to check the rule; renames matched. Cost:
three to four weeks, machine time only, no paid runs. Threats: the rule is
syntactic (a `def` of a literal is not all that "data" means); one language;
bots and generated files; large sweeps, as tonight's one merge shows (57.3%
of changed parts docstring only with it, 38 to 40% without the three
largest). Where: MSR, as a short paper or a data paper. A reviewer will ask
"so what": the paper needs a decision that the number changes.

**A controlled comparison (questions A and B): the only one with a real
claim, and the costly one.** Claim: checking an agent's write against the
definitions that it read, and not the files, removes X of the needless
redoing at an equal rate of joint passes. Smallest study: about 100 task
pairs from row 29's public set, four conditions, two models, three seeds:
some 2,400 runs of a pair. Cost: six to ten weeks to build (a definition
cutter for the tasks' languages, reads logged in the harness, the check), and
paid runs that I put, as a guess, at a few thousand to low tens of thousands
of dollars; spending is the owner's call. Threats: the tool surface changes
with the condition and confounds it; the tasks were made to conflict; models
change under the study; and rows 29 to 31 show a field that publishes
monthly, so the same ablation may appear first elsewhere. One more, said
plainly: this study does not need this store. It tests an idea that the
store happens to hold, and a reviewer will ask why Rama is in it. Where:
FSE, ICSE or ASE; AIware; an LLM4Code workshop.

**A benchmark: no.** Row 29, row 31 and "Passes Alone, Fails Together"
(arxiv.org/abs/2609.25396, title seen only) already fill that place.

**Later, and only if the store is lived in: a data set.** Months of acts
with their reads, refusals among them, at the grain of a definition. The data
sets of row 31 are pull requests and text. Cost: half a year of use or more,
and no extra runs. Threats: one project; its people's consent. Where: MSR's
data track.

## 5. The procedure's weakest points

As a reviewer who wants to reject would put them, each with its cheapest
answer.

1. **The headline numbers are true by construction** (pass B, pass D step 1,
   the second turn). Answer: give each as one line, passed or failed, and
   lead with what was refused and what is missing.
2. **One of everything:** one repository, one file, one run in each cell, two
   months. Answer: run each shared-lane case in both orders of the two
   writers; run builder 4's counter, which needs no store, over three to five
   other public Clojure repositories.
3. **The guesses were written by the designer of the measures, and several
   cannot fail** (3, 7, the second turn). Answer: mark each guess "by
   construction" or "open", and score only the open ones.
4. **Arm K rests on a matcher that nobody checked.** Answer: draw 50 matches
   from each rung and 50 "new", and label them by hand or against
   `git log -L`; give the precision of each rung.
5. **Arm H is content by text, so it is not the strong form of the idea.** A
   changed blank line is a new thing. Answer: say so, and count how many of
   H's new parts are builder 4's "comments and blank only" or "docstring
   only" (docstring only: 57.3% of changed parts, 38 to 40% without the
   three largest commits).
6. **The git control is a merge by lines, which mixes grain with store.**
   Where the store "lets through what git stops" (case 3), a merge by
   structure might too. Answer: one more column: git over the same file laid
   out as a file for each part (row 14's layout). An hour's work, and it
   separates what the grain does from what the store does.
7. **The six cases are the designer's, and their weights are unknown.**
   Answer: weigh them by rows 17 and 18, or count in this repository's own
   history how often two sessions changed one file between two merges, and of
   which case each was.
8. **"Still reads as Clojure, and the pure proof passes" can miss case 5.** A
   call of a name that is gone fails only when its namespace is loaded.
   Answer: load every namespace of the tree, or run clj-kondo for unresolved
   symbols, and report both.
9. **Pass E's classes and its reading of "CRUD" are one session's, with no
   second rater.** Cut C shows how a rule by rows can err: 7 functions were
   joined to their `declare`. Answer: give the shares with each doubtful
   class moved each way, and check 100 forms by hand.
10. **No baseline for "how do I optimise for building in Softland".** Pass D
    times a loop through files, and nothing is held against building in
    files. Answer: one task done twice by one agent, once in a worktree and
    once as acts in a lane with the tree brought out; count calls, tokens and
    time. One case, but the right comparison.
11. **A bug in tonight's program can read as a fact about the store** (pass B
    names one of its own). Answer: for each "the store cannot", quote the
    gate's word or the line of source, as some results already do.

## What I could not check

- **Every source.** None was opened (see the top). Each "S" is a search
  summary; each number should be read in its paper before it is used.
- Recalled and not confirmed tonight: that Crystal found textual conflicts in
  16% of merges (R-m); the 34% of row 16 as I remember it against the
  summary's 35%; codeq's rule of identity; Unison's SQLite format; that
  Worlds checks reads at commit; when Stellation ended; Lamdu's storage;
  tangled commits; Kythe's edge for declarations.
- Row 28's details come second hand (InfoQ, ZenML and others quoting the
  posts). I recall, and did not confirm, that Cursor's post calls agents
  under optimistic control risk-averse.
- "Passes Alone, Fails Together", Claim Plane's study of 30 pairs
  (arxiv.org/abs/2608.00947), "Tracking State Footprints"
  (arxiv.org/abs/2610.03140) and Collide MCP: titles and abstracts only. Any
  of them may already answer question A in part.
- Whether a structured merge tool with a Clojure grammar exists (Mergiraf
  uses tree-sitter; its list of languages was not seen).
- Pass C's result, pass D's three changes, pass E part 2, the two writers'
  table, and `LOG.md`: not read, or not written when I read.
- Dates and counts of my own in section 4 (weeks, runs, cost) are estimates
  with no source.

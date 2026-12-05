# Builder 1's notebook

Times UTC, 5 December 2026. "Ran" is what a run printed; "read" is what I read
in source; "judge" is mine.

- 19:37 Read PROTOCOL.md, common.md, builder-1.md. Started the runtime on
  port 8500 (`clojure -M:runtime -m softland.runtime.main serve
  --stand-in-google --first-person-email first@example.com --port 8500`),
  log in scratch `b1/runtime.log`. Read MODEL.md whole, client.clj,
  drive.clj, the commands of main.clj, words.clj, query.clj, the limits of
  declaration.clj and text.clj.
- 19:39 Probe (scratch `b1/probe/p.clj`). Ran: sign-in of the first person
  through the stand-in, a program asked as agent `experimenter` and her yes,
  all from Clojure with `softland.runtime.drive`; `:make-lane` with marked
  keys; `:open-session` for a run and a second connection in that session
  (the run is `:run.<session>`); a lend from the agent to the run (one act
  under the agent's permission from the making, `:lent-from` it); `:send-all`
  as the run; reads of entity, points-at, range, acts.
- 19:39 WALL (ran): a value of 70,000 `x` with no space could not be sent at
  all. The command line's library refused the frame before sending it:
  `{:could-not :read-the-frame :why :a-token-too-long}`. Read:
  `softland.wire.frame/max-token-chars` = 65,536, the longest run of
  characters with no whitespace or EDN delimiter, scanned with no knowledge
  of strings. So a value over the limit whose text holds a run that long
  never reaches a gate; one with spaces does, and the gate refuses it
  `:value-too-large` (ran, 70,002 bytes of `x `).
- 19:40 Read: a `:range` read of more than `:max-places-of-one-run` (20,000)
  places gives a word, not a part. No read gives a lane whole. Fork:
  `read-lanes` reads 16 ranges over the UUID text (`[#uuid 0000…]` to
  `[#uuid 0fff…]`, …), and cuts a range by one more hex digit when the read
  path says it is too large. Entities must be UUIDs (all of ours are).
- 19:42 Pass A ran (`bin/x1 census`, 12 s). 3,868 files; 3,551 text; 317 not
  text; 3,296 fit as one value (85.2% of files, 17.9% of bytes). The
  orchestrator's script: 3,283 fit, 330 not text. The 13 between are git's
  13 symlinks (mode 120000): git keeps each as a blob whose bytes are the
  link's target, which is UTF-8 text; the script read the working tree and
  counted a link as not text. Fork: I count from git's blobs, so "text" here
  is 3,551 files, 13 of them symlinks; a symlink made again from the store
  is a plain file holding the target's path, whose git id is the same.
- 19:43 Pass B over "kept", cut B, arm K (`bin/x1 pass-b-kept`, 16 s with
  the JVM): 135 files, 6,097 parts, 112 acts, all accepted, 28,239 facts;
  project from 16 range reads (3.5 s), 135 of 135 the same as git. Builder
  2's cutter was there and used: 96 files cut by it (93 .clj + 3 .edn), none
  fell back. Two parts over the limit, both in run_again_fixture (`acts.edn`
  125,682 bytes, `tables.edn` 379,123 bytes as one form each), chunked.
- 19:44 Probe 2 (scratch `b1/probe/p2.clj`): a lane `work` building on a
  base lane; a change in work covers base (read through [work base] gives
  work's); project through both lanes; compare says the changed file
  differs; a replace naming work's own fact: accepted; a retract: accepted,
  and a read gives `:holds :nothing-here` from work.
- 19:44 Wrote `src/CORE-READY.md`.
- 19:45 Orchestrator: additions-1.md (arm H in pass C; a third builder on port 8900 builds on the core). Added to the core `another-run!`, `lend!`, `file-id`, `file-parts`, `project-file!`, `replace-text-facts`, `new-part-facts`; probe 3 ran them (scratch `b1/probe/p3.clj`). Ran: a second run lent `work` only could not see the base: the read left it out, and the file was not found. A run must be lent each lane of its read list. Added to CORE-READY.
- 19:45-19:50 Pass B (`bin/x1 pass-b`): cut A over "all", cut B over
  "text", src-store cut B with its acts kept, control 1. Ran: cut A 3,296
  of 3,868 back, 37 refused `:value-too-large` (all Clojure/EDN, each
  alone in its act), 218 checked in the program and not sent; cut B 3,551
  of 3,551 back; control 1 the same SHA-256 twice. Then it threw in control
  2: my bug (I passed a lane's id where the lane map was wanted; the
  runtime refused the word `:make-lane`, `:builds-on-has-no-form`).
- 19:50 Pass C arm K started; it hung after 4 commits. Mine: a nested use
  of one 8-thread pool (files in parallel, each reading its parts in
  parallel on the same pool) deadlocked. Files are now read one after
  another, parts in parallel. Restarted 19:51.
- 19:52-19:57 `bin/x1 pass-b-rest`: "text" cut B again (the lane of the
  first run was lent to a run that ended with its JVM; I kept no record of
  the agent's permission in it, so I imported again rather than lend it
  anew), control 2 (3,550 same, 1 differs, the file changed), one-file.edn.
- 19:57 Cut C (`bin/x1 cut-c`), edges from builder 2 at
  `scratchpad/shared/edges.edn` (30,700 edges: 567 requires, 30,133 uses).
  First run: q1 and q2 equal the edges file; 1,346 edges not joined. Read
  why: builder 2's cutter starts the gap after a form on the row where the
  form ends, so "the last part whose row is not after the definition's row"
  was a gap for every one-line form (defrecords of schema.clj). Fork: the
  join takes the last part that is no gap. Q3 also counted markdown
  sections as definitions; restricted to Clojure forms. Run again 20:00.
- 20:00 Cut C second run: all 30,700 edges joined; q1 and q2 equal the
  edges file; q3 differs by the 7 functions that have a `(declare …)`
  before them (clj-kondo's row of the definition is the declare's row).
  Left as found: it is what the join by rows gives. RESULT written.
- 20:01 Arm N started beside the end of arm K.
- 20:03 Arm K replayed all 97 commits, its 4 checks equal git (34, 50, 53,
  59 files), then threw in the fold (`fold-tree`): a page of the lane's
  acts gave a word, not acts, and my code compared a nil stamp. The JVM
  ended before the summary was written, and I had not written the lane's
  id anywhere: the K lane can no longer be named, so the fold is tried on
  arm N. Fixed: the lane's id is the first line of each arm's file, the
  summary is written before the fold, the fold keeps the words that the
  read gave. Arm N was killed at 45 commits and started again at 20:04
  (first try kept in scratch `b1/arm-n-commits-first-try.edn`).
- 20:06 Tried once, at the orchestrator's pointer: the `:held` read, to
  name the lost K lane again (scratch `b1/probe/p5.clj`). Ran: with no
  lane named, the read path refuses it,
  `{:could-not :read-the-query :why :lanes-not-named-one-way :at :lanes}`;
  with one lane named (the agent's own lane), it gives what the agent holds
  in that lane. Read (query.clj, `:held-of-one-lane`): `:held` reads one
  named lane only. No read gives the lanes that a party holds a permission
  in. Finding: a lane whose id was not written down cannot be found again
  by the program that made it. Not tried further; going on with N and H.
- 20:21 matcher-sample.edn and matcher-sample-rungs.edn are in runs/pass-c/ (arm K's matcher run once more with nothing sent; its fact count per commit equals the store replay's for 97 of 97 commits).
- 20:11 Arm N done: 97 commits, 4 checks equal git; the fold tried once
  on N: tree at f33177cb from 70 accepted acts by stamp, 34 of 34 equal.
- 20:12 Arm H tried first on 4 commits (scratch `b1/probe/p6.clj`): past
  trees by reads alone equal git. Then the whole run, 20:12–20:19: 97
  commits, 4 checks equal git by reads alone. No act refused.
- 20:21 Addition E: arm K's matches were counted, not kept, so the
  matcher was run once more with nothing sent (the lane's state kept in
  that run). Its fact count per commit equals the store replay's, 97 of 97.
- 20:22 Why K costs more than N (judged after a run with no store): the
  tally of replaced keys says `:part/order` 25,930 and `:part/of` 2,979;
  the "equal text anywhere" rung gives gaps (same text everywhere) the
  first unclaimed old gap, across files too. Recorded, not changed: the
  rungs are the procedure's.
- 20:23 Arm K run again (same code, now writing its lane's id first and
  its summary before the fold) so that the fold can be tried on K as
  planned; the first K run's files are kept in scratch `b1/k-first/`.
- 20:33 Arm K's second run: the same facts and acts for each of the 97
  commits as the first; checks equal git. Its fold threw nothing this time
  but the read gave a word: `[:acts 0 1000]` on the K lane ->
  `{:could-not :reach-the-store :threw CallbackException :said "Callback
  failure"}` (the same word, I take it, as the first run's lost fold).
  Probe (scratch `b1/probe/p7.clj`, the K lane adopted by `:held` on the
  named lane and lent to a new run): pages of 100 and 10 are given; every
  act alone, stamps 0 to 334, is given. A page of 1,000 on the N lane (258
  acts) was given. The kernel killed a process for memory during this run
  (whose, not known; the runtime still answered). Fork: the program reads
  acts 100 at a time (`x1.line/acts-page`).
- 20:34 `bin/x1 fold k …`: K's tree at f33177cb from its acts by stamp,
  34 of 34 equal git. Pass C RESULT updated; `pass-c-report` run again.
- 20:39 Addition 3: the night's acts as files, runs/log/1/ (20 lanes, 33 files, LANES.md). Runtime on 8500 left up.
- 20:39 Runtime on 8500 stopped (orchestrator's word: memory for 8900). curl: no answer (exit 7). own-logs copied into runs/log/1/own-logs/.

# Builder 3's notebook: two writers on one file

Times are UTC, 5 and 6 December 2026. "Ran" = a run printed it; "read" = read
in source; "judged" = my view.

- 19:52 Read PROTOCOL.md, common.md, additions-1.md, builder-3.md, CORE-READY.md,
  `src-store/MODEL.md` whole, `x1.core`, `x1.line`, `x1.cut`, the command
  line's `write!`, `raised!`, `act-of`, `with-line*`.
- 19:52 `free -g`: 6 GB free, 8 available. Started the runtime on 8900,
  `SOFTLAND_HOME=scratchpad/b3/home` (log `scratchpad/b3/runtime.log`). It
  listened by 19:54.
- 19:53 **Fork: the file.** Read: `gate/stamp.clj` at the subject has one
  function (`next-stamp`), `door/words.clj` two. Too few for cases 1, 4, 5.
  Took `src-store/softland/store/door/text.clj` (15 functions, 9,717 bytes),
  which the store's pure-proof exercises (the one text of a value).
- 19:53 **Read, `:based-on`:** `x1.line/send-facts!` makes acts with
  `:version :who :lane :permission :facts` and no `:based-on`. The command
  line's `write!` (`act-of`) carries neither `:based-on` nor `:replaces`.
  So the acts of this pass are made by my own code (`x1.b3.two-writers/send-act!`),
  each with `:based-on {fact-id stamp}` of what the writer read.
- 19:53 **Fork: what `base` holds.** The brief says `base` = `src-store`. The
  pure-proof needs `test-store` and `deps.edn` too, so `base` holds
  `src-store`, `test-store` and `deps.edn` at the subject (cut B, arm K), so
  that a tree brought out of the store can run the proof.
- 19:56 Started a JVM with a socket REPL on 5593 (`-Xmx1500m`, the classpath
  of `bin/x1`) that loads `x1.b3.two-writers`, so that one line to the
  runtime is kept across steps (`scratchpad/b3/repl.py` sends a file of forms).
- 19:58 Ran the git control for all six cases (`git-case`): cases 1, 4, 5
  merged ("Merge made by the 'ort' strategy."); 2, 3, 6 stopped with
  "CONFLICT (content): Merge conflict in src-store/softland/store/door/text.clj".
- 19:59 Ran `setup!`: signed in on 8900, lane `base`, import of
  src-store + test-store + deps.edn: 60 files, 64 acts, 64 accepted (16.5 s).
- 20:00 Ran case 1, S-fresh, as a try: both acts accepted (stamps 4, 5), file
  out with both edits, cutter reads it (38 parts, no nil).
- 20:01 The orchestrator said builder 5 signs in to 8900 too, with lanes of its
  own; the runtime on 8900 is to be left running at the end. It was already up.
- 20:01 Started all cases (S-fresh, S-held but for case 3, L) and, once, an act
  in a fresh `shared` that names the base's fact in `:replaces`.
- 20:00 All cases ran (records: `runs/two-writers/runs.edn`, git: `git.edn`).
  No act was refused but case 2 S-held R2 (`:replaced-fact-not-current`). The
  once-act naming the base's fact in `:replaces` from a fresh `shared`:
  refused, `:replaced-fact-not-current`, stamp 3.
- 20:00 **Ran, case 3:** the two new parts both have `:part/order` 39936 (last
  38912 + 1024; both writers read the same last). Through `[shared base]`,
  `core/project!` put r2-added first (offset 9724) and `core/project-file!`
  put r1-added first, on the same lane at the same moment. In L, `project!`
  put r1-added first in both orders of lanes. **Read in source:** `project!`
  sorts parts by order over the keys of a hash map of entities;
  `file-parts` sorts over the order of the `:points-at` answer. Neither
  breaks a tie, so which comes first is decided by where the two random
  UUIDs fall in a map: two readers of the core disagree.
- 20:00 Ran `raised` (the command line's `raised!`, called in this JVM as the
  reader run with a credential file of its own and `::leave-file`) for each
  changed place in L with lanes `base,l1,l2`, `l1,l2`, `l2,l1`.
- 20:01 Brought `base` alone out: 60 of 60 files the same as git (control).
  Started the pure-proof in each of the 24 trees, one after the other
  (`scratchpad/b3/proofs.sh`, `-J-Xmx1g`).
- 20:01 A careless command of mine, `rm -rf trees/case-3-s-fresh-one-file/..`
  in my scratch, was refused by `rm` ('..'); nothing was removed (25 trees
  still listed). Written down because it was wrong to type.
- 20:07 Pure-proof done in 24 trees (`two-writers/proofs.tsv`): 754/0 in all
  but case 5 (compile error, exit 1, all five trees). ~14–23 s each.
- 20:08 One place read through `l1,l2,base` (case 2): one place answer, lane
  l1, `:left-out []`; nothing about l2.
- 20:09 Wrote `two-writers/RESULT.md`; copied the forms sent to the REPL and
  the proof runner to `src/x1/b3/driver/`. Only then read LOG.md's entry 10
  (the orchestrator's guesses); held against them in the report.
- The runtime on 8900 and the REPL JVM on 5593 are left running (the
  orchestrator stops the runtime; the REPL JVM is mine and can be stopped).
- 20:09 Stopped my REPL JVM (5593) to free memory; the runtime on 8900 stays up.
- 20:12 The orchestrator asked for additions-2 section A. Read it.
- 20:13 Restarted the REPL JVM (5593); ran git by parts (`git_parts.clj`),
  both layouts, six cases: clean 1, 4, 5 (both), 3 (names only); conflict 2,
  6 (both), 3 (ORDER: "CONFLICT (content): Merge conflict in ORDER").
- 20:14 Signed in again (kept credential), new `base` (64/64 accepted); ran
  S cases 2 (fresh, held), 3 (fresh), 6 (fresh, held) with R2's act first.
  Case 6 S-held: careless R2 first is taken, careful R1 refused.
- 20:15 Ran `why.clj`: both `:places` and `es` are PersistentHashMaps; the
  tie in case 3 follows their hash order. Wrote part 2 of RESULT.md.
- 20:17 Stopped my REPL JVM again; runtime on 8900 up.
- 20:36 additions-3: restarted the REPL JVM; the runtime on 8900 did not
  answer (ConnectException, curl 000, no process). `dmesg`: OOM kill of java
  pid 14608 (anon-rss 2.97 GB) at about 20:32 UTC. Nothing could be read
  back. Wrote `runs/log/3/LANES.md` from my records; stopped my REPL JVM.

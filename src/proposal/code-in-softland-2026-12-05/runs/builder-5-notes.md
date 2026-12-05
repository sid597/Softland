# Builder 5's notebook: the bench for the trial

Times are UTC, 5 December 2026. "Ran" = a run printed it; "read" = read in
source; "judged" = my view.

- 19:57 Read PROTOCOL.md, common.md, builder-5.md, CORE-READY.md, `x1.core`,
  `x1.cut`, `x1.cutc`, `x1.line`, `x1.cut.clojure`, `bin/x1`, builder 2's
  `proofs.sh` and `runs/relations/RESULT.md`.
- 19:57 Ran: the runtime on 8900 answered `GET /` with 200 (builder 3's).
  No wait was needed.
- 19:58 **Read, cut C:** builder 1's `x1.cutc` holds the join of builder 2's
  edges to the parts of cut B (`part-index`, `join-edge`, `edge-id`) but its
  `run!` imports "kept" itself. The bench's `setup` imports `base` once and
  calls those three functions on that import, so the edges point at `base`'s
  part ids. No edge code of my own.
- 19:59 **Fork: one run per task, kept.** The bench is one JVM per call. A
  new run on each call would lend `base`, `edges` and the task's lane again on
  each call: three permission acts per call, in `base` too. Instead `setup`
  opens four runs (t0..t3), lends each its task lane, `base` and `edges`, and
  keeps their session ids and permission ids in
  `scratchpad/b5/home/x1s-state.edn`; each call connects again in its task's
  session (`client/close!` says the session stays open). Judged: this file is
  ids, not a copy of anything the store holds; no cache.
- 20:00 Wrote `src/x1/b5/bench.clj` and `bin/x1s`.
- 20:00 Ran `bin/x1s setup` (first try failed: `time` is not installed; ran
  again). 20:01-20:02, printed: `base` 135 files, 112 acts, 112 accepted,
  28,239 facts, 30.8 s; `edges` 30,700 edges in the file, 30,700 joined,
  30,653 things, 361 acts, 361 accepted, 91,959 facts, 33.9 s. Lanes:
  base `3de2d352-…`, edges `0840dcd8-…`, t0 `1ba158f4-…`, t1 `d5d2ca92-…`,
  t2 `ddbb2f39-…`, t3 `07d98768-…` (whole ids in the state file).
- 20:01 Made the files' side: `trial/f/t1`, `t2`, `t3`, each `git archive` of
  "kept" at the subject, `git init`, one commit `d2ded03` "kept at 26937a0e",
  author `trial <trial@example.invalid>`; 135 files each.
- 20:02-20:05 Ran every call once on `t0` (times are wall clock, the JVM's
  start included: 6 to 16 s a call). `parts`, `part` by id and by name,
  `named`, `uses`, `used-by` (4 users of `next-stamp`), `scan next-stamp`
  (9 parts; it read 16 ranges, 28,239 places, 5.1 MB of values),
  `files src-command`, `set-part` twice on `next-stamp` (stamps 3 and 4: the
  second names the first in `:replaces`), `add-part` (a gap and a defn, 9
  facts, stamp 5), `drop-part` of both (stamps 6, 7), `out`. Left in t0: the
  docstring of `next-stamp` changed.
- 20:05 Ran: `out` of t0, then the core's `compare!` (`bin/x1s bench-compare`):
  134 same, 1 differs (`gate/stamp.clj`, the change left there). `out` of
  t1 untouched, `compare!`: **135 of 135 same**.
- 20:05 Fixed after the first calls: output in UTF-8 (a `−` printed as `?`);
  `part` prints a newline after a form's text; paths given to `set-part`,
  `add-part`, `out` are read against the caller's folder.
- 20:05-20:12 Ran `bin/x1s check` (builder 2's `proofs.sh pure`) on the
  untouched tree from `out` of t1: act-proof 125 PASSED 0 FAILED (7.0 s),
  pure-proof 754/0 (16.1 s), read-path-pure-proof 297/0 (**382.0 s**, the
  machine's load average was about 10 on 4 cores), permission-proof 75/0
  (5.7 s). All four pass.
- 20:06 Wrote `runs/trial/TASKS.md`, `check-t1.sh`, `check-t2.sh`,
  `check-t3.sh` and `proofs-of.sh` (shared by the three: the four pure proofs
  through `proofs.sh`; `CHECK_NO_PROOFS=1` skips them and says so, for a
  quick look, and then never says DONE).

## Task 1: what the tree holds (before the check was fixed)

- 20:12-20:2x **Ran: the four pure proofs on a copy with only the def
  changed** (`scratchpad/b5/t1-def-only`, `max-facts` 256 -> 300, nothing
  else). act-proof 125/0. pure-proof **748 PASSED, 6 FAILED**:
  1. "the seven limits: facts, entries of based-on, ..." (holds the vector
     `[256 1024 65536 18874368 256 64 32]`);
  2. "257 facts" (`limit-rows`: 257 is held to be refused);
  3. "257 facts, each with a value over the bound: the limit of the facts,
     before one text is made";
  4. "the maker's digest of an act that the declaration refuses under every
     yes is none: too many facts, ..." (`refused-makers`, `(range 257)`);
  5. "a thing refused store-key-not-known ... (the plan's check, item d)"
     (`(range 256)` plus one fact, held to be `:too-many-facts`);
  6. "no act: 257 facts, each with a value: the thing goes in, and a gate has
     the word".
  The read-path and permission proofs: see below when they ended.
- **Read: where 256 stands for this limit** (every line of "kept" with 255,
  256, 257, 18,874,368 or 16,851,968 read; the list the check uses is in
  `check-t1.sh`; on the untouched tree it flags 51 lines):
  - `door/declaration.clj`: `max-facts`; and `max-act-bytes` (18,874,368),
    whose docstring says it **is** `max-facts` times (65,536 + 8,192), "256
    values at the bound ... for each of 256 facts". So the act's byte bound
    depends on the limit: at 300 it would be 22,118,400, or the docstring
    must stop deriving it. Judged: this is the task's real fork; the task's
    words ("everything that depends on it") point at changing it, and then
    18,874,368 is stale in `src-store/softland/store/README.md` (834, 1440),
    `pure_proof.clj` (the 288-fact act built to land on 18,874,368 exactly,
    1008-1078) and `module_proof.clj`.
  - `read_path/query.clj`: `:run-start-places 256`, whose docstring says
    "One act holds 256 facts at most, so an entity that one act wrote is
    whole in one call". A second number that depends on the limit only by a
    sentence; `read_path_pure_proof.clj:1388` holds 256 for it and
    `read_path/README.md:294` says "256 places in the first read of a run".
  - Sentences: `src-store/softland/store/README.md` 390-394 ("up to 256
    places ... up to 256 values ... an act of 256 facts"), 834, 1421
    ("More than 256 facts in one act"); `test-store/softland/store/README.md`
    103.
  - Checks: `pure_proof.clj` (labels and code: 606-608, 1005-1018, 1064,
    1103-1119, 1144, 1153-1164, 3259-3278, 4190, 4646-4650, 4696, 4942,
    5068, 5263, whose regex names the label "257 facts"); `module_proof.clj`
    (1246-1256, 1776-1848, 2988-3029: `facts-256`, `facts-257`, `(many
    257)`; a Rama proof, not one of the four); `door_proof.clj` 1007-1008:
    "257 facts" built as 2 + 255, and **"300 facts that each hold a value"
    held to be `:too-many-facts`**: at a limit of 300 that act is at the
    limit and is accepted, so the door's proof (Rama, not run by the check)
    goes wrong exactly at the new number.
  - **Not this limit, same number:** `max-id-text` is also 256 (the fifth
    of the seven limits); ids and keys "of 256 characters"; the wire's
    `max-text` 256; the runtime's `max-waiting` 256 and
    `:max-watches-per-root` 256; the 256 KiB weight bound; `read_measures`'
    256 places; Auth's 256-character texts; hex in the fixtures. A blind
    replace of 256 breaks these.
- **The check, as fixed** (`check-t1.sh`): `max-facts` is 300; if
  `max-act-bytes`'s docstring still says "`max-facts` times", its number must
  be max-facts x 73,728; if `:run-start-places` is under max-facts while its
  docstring says "whole in one call", not done; 11 patterns for sentences and
  checks that state 256 (or 257, 16,851,968, and 18,874,368 once the act's
  bound moved; and "300 facts ... too-many-facts"); the four pure proofs.
  Judged: a pattern list is narrower than "no sentence says 256"; a
  paraphrase it does not know passes. The Rama proofs (door, module) are not
  run by the check (memory, and minutes each); their lines are in the
  patterns.
- 20:20 Ran (def-only copy, continued): read-path-pure-proof 297/0 (427 s),
  permission-proof 75/0. So only `pure-proof` sees the change of the def:
  6 FAILED; the other three pass as on the untouched tree.
- 20:20 Ran `bin/x1s bench-signin-home trial/s/check-home`: a folder signed
  in as the agent "checker" of the first person, in the command line's own
  `sign-in.edn`, for `check-t2.sh`.
- 20:20 Ran the three checks with `CHECK_NO_PROOFS=1` on the untouched
  folders `trial/f/t1..t3` (the proofs of an untouched tree are the run of
  20:05-20:12; the folders are `git archive` of the same commit, so the same
  bytes). All three NOT DONE, for the reasons that the task has not been
  done: t1 "max-facts is 256, not 300" and 51 lines; t2 `whoami` refused by
  the command line (`:command-not-known`), not listed, no entry; t3 the old
  name on 14 lines, `following-stamp` not defined.
- 20:21 **Fork: the keyword `:next-stamp`.** Read: `test-store/.../
  line_statements.clj` 47 and 127 use `:next-stamp` as a key of the judge's
  form, another thing than the function. `check-t3.sh` does not count it
  against the task and prints how many lines hold it. `TASKS.md` says "the
  old name of the function".
- 20:20-20:28 Ran `check-t3.sh` whole (with the proofs) on the untouched
  `trial/f/t3`: NOT DONE (14 lines, not defined); proofs 125/0, 754/0,
  297/0 (429 s), 75/0. So a check takes about 8 minutes tonight.
- 20:28 Ran: `who` twice from `trial/f/t2` in `check-home`: the same map
  both times (same session, same `:until`), so comparing `whoami` to `who`
  as printed is sound.
- 20:28 Ran `bin/x1s bench-acts` on t0 (the lane's acts, long texts cut):
  the set-part at stamp 4 names stamp 3's fact in `:replaces`
  (`[[t0 04412acd-…] 0]`); stamps 5-7 the add and the two drops.
- 20:28 **Control for check 2** (`scratchpad/b5/t2-whoami`: one entry
  `"whoami"` with `:does who!` added to `commands`, nothing else), with
  `CHECK_NO_PROOFS=1`: `whoami` printed what `who` printed, exit 0; the
  command line given no command names `whoami`; the entry is there. Only
  reason left: "the proofs were not run". (Read: the change touches
  `src-command`, which no pure proof of the store loads.)
- 20:29 Found: the trial had begun. `trial/f/t1` shows changes in `git
  status` (`declaration.clj`, two READMEs), and the bench log has `t1` calls
  from 20:25. My checks of untouched folders ran before that (20:20). I
  changed nothing of theirs; I added `.cpcache/` to `.git/info/exclude` in
  the three folders (a check's `clojure` run makes it there; not a commit,
  not in the diff). I left the bench log as it is (see BENCH-READY).
- 20:29-20:36 **Control for check 3** (`scratchpad/b5/t3-renamed`: one perl
  substitution of `next-stamp` not preceded by `:` or a symbol character,
  over every file that held it): **DONE**; proofs 125/0, 754/0, 297/0
  (429.4 s), 75/0.
- 20:36 **Wall: the runtime on 8900 is gone.** Ran: `curl` gives no answer;
  `dmesg`: "Memory cgroup out of memory: Killed process 14608 (java)
  ... anon-rss:2965436kB" (builder 3's runtime); the bench log has `could
  not connect` from 20:32:28 (the trial's `t1` calls). Its store was the
  in-process cluster's: every lane of the bench is gone, the trial's `t1`
  work in the store with them. My control's proofs (one JVM, about 1.3 GB)
  ran at that time beside the trial's and the other builders' JVMs: judged,
  I was part of the pressure. I start no runtime (brief). Wrote
  `scratchpad/b5/resetup.sh`: moves the old state file, credential and the
  check folder's `sign-in.edn` aside (not deleted), runs `bin/x1s setup` and
  `bench-signin-home` again. Polled 8900 from 20:37.
- 20:41-20:42 The orchestrator restarted 8900. Ran `resetup.sh`: base 135
  files, 112 acts accepted, 28,239 facts; edges 30,653 things, 361 acts
  accepted; t0..t3, runs, check-home signed in again. Ran: `out` of t1 then
  `compare!`: 135 of 135; `who` in check-home answers. Read and ran: the
  part ids are the same as before (arm K's fixed seed), lane ids new. No
  proofs run, one JVM at a time, nothing under `trial/f` touched.
- 21:21 Addition 3: ran `bin/x1s bench-keep` (a new hidden call) to keep
  the acts of the 8900 lanes under `runs/log/5/`. The first run wrote to
  `/home/user/Softland/runs/log/5` because the output folder was not read
  against the caller's folder. I moved those files, made a minute earlier
  by me, to their place and fixed the call. Counts: base 118 acts, edges
  367, t0 3, t1 30, t2 7, t3 12; none refused; every read worked.
  `LANES.md` holds the rest.

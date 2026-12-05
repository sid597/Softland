# Builder 2's notebook

Times are UTC, 5 December 2026 unless said.

- 19:37 Started. Read PROTOCOL.md, common.md, builder-2.md.
- 19:37 Fork: my code that is not the cutter lives under `src/x1/b2/`
  (`x1.b2.*`), so that it cannot collide with Builder 1's namespaces.
  `x1.b2.git` reads the subject from git (never the working tree).
- 19:37 Fork: my launcher is outside the repository,
  `/tmp/claude-0/s/224808294213/scratchpad/b2/x1b2 <main-ns> args...` — the
  classpath of `bin/x1` plus `clj-kondo/clj-kondo 2025.06.05`. `bin/x1` is
  Builder 1's.
- 19:38 Ran `x1.b2.cutter-check` (34 s): 814 Clojure/EDN files, 809 cut, 5
  nil (rewrite-clj cannot read `byte/1` in four rig files and an invalid
  keyword in one EDN), none in "kept". Same parts twice for all 814. Two
  parts over 65,536 bytes, both test-store fixture maps. See
  `runs/cutter/RESULT.md`.
- **19:40 THE CUTTER IS USABLE.** `x1.cut.clojure/parts` at
  `src/x1/cut/clojure.clj`, as the contract says. It requires
  `rewrite-clj.parser`, `rewrite-clj.node` and `softland.store.act` (for
  `readable-keyword?`; `act` has no requires), so it needs `src-store` and
  rewrite-clj on the classpath, as `bin/x1` gives.
- 19:40 Ran `x1.b2.sort` (4 s): pass E's sort, 1,226 forms of kept source.
  `runs/pass-e/RESULT.md` part 1. Fork: the wire's `words` sorts as a
  value (no symbol, no call), so the "table" case of part 2 stays the
  command line's `commands`, as the brief prefers.
- 19:42 Ran `x1.b2.relations` (14 s), clj-kondo 2025.06.05 as a library.
- **19:42 EDGES READY for builder 1:**
  `/tmp/claude-0/s/224808294213/scratchpad/shared/edges.edn` — a vector
  read with `clojure.edn` (first line a `;;` comment): 567 `:requires`
  then 30,133 `:uses` edges, the shape of builder 2's brief. A use's
  `:from :row` is the row of the using definition (meets cut B's `:row`);
  693 top-level uses have no `:var` and no `:row`. Java class usages are
  counted in `runs/relations/summary.edn`, not edges.
- 19:43 Control: `git worktree add --detach` of the subject in
  `/tmp/claude-0/s/224808294213/scratchpad/b2/control`. Four pure proofs
  there (`src/x1/b2/proofs.sh`): act 125/0, pure 754/0, read-path-pure
  297/0 (274 s: the machine is shared), permission 75/0.
- 19:44 Runtime on 8600 started (listens after ~35 s).
- 19:45 CORE-READY.md read. Pass D program: `src/x1/b2/loop.clj`, a command
  per step; the lanes kept in `scratch/b2/state.edn`.
  **Awkward 1:** a run is one sitting, so a lane lent to the run of one JVM
  is not the next JVM's: each new JVM must ask the agent to lend each lane
  again (`line/lend!`) — the store knows the lane, the program must keep
  which lanes are "base" and "work" outside the store.
  Fork: base imported with arm N ids (made from path, kind, name), so that
  a later step finds "the part max-facts" by computing its id, not by a
  read. **Awkward 2:** with arm K ids it would need a read by name
  (`:part/name` is marked, so `points-at` would do it, but the name is not
  unique across files: it needs `:part/of` too, and no read asks two keys).
- 19:46 `setup`: base = 135 files of "kept", 112 acts, 112 accepted, 28,239
  facts, 18.5 s. work builds on base.
- 19:47 `tree-0`: through [work base], 16 range reads, 28,239 places,
  4.7 s; 135 of 135 equal to git's ids (`compare`).
- 19:48 `x1.b2.cases model`: lane `model`, builds on base, marks
  `:model/makes :store-key/of :command/of :limit/name`.
- 19:49 Makers checked offline against the original text: the six limits
  and `store-keys` come back byte for byte once docstrings are written as
  source writes them (pr-str writes a line end as `\n`: first try failed on
  every multi-line docstring). `commands` comes back equal as forms, not as
  bytes (6,100 against 6,188): two entries (`write`, `read`) break their
  line where the others do not, and a line break inside an entry is no fact.
- 19:51-19:56 Five proofs on the tree from the store (t0): act 125/0, pure
  754/0, read-path-pure 297/0 (318 s), permission 75/0, door 292/0 (123 s).
  Control door-proof on the clean checkout (20:00): 292/0 (143 s). Equal
  counts, all five. Load average ~14.5 on 4 cores at the time (other
  builders): every time is an upper bound under load.
- 20:02-20:07 c1 (max-facts 256 -> 300, act into work, no :replaces since
  work held nothing there and a base fact cannot be replaced from work):
  accepted, 282 ms; tree 8.3 s, 134 same + declaration.clj differs (as it
  must); pure-proof 748/6 FAILED (the limits' own checks), others pass.
- 20:07 My mistake: `-main`'s `finally (System/exit 0)` swallowed a throw
  (`slurp` of /proc/loadavg gives "Invalid argument"), so c1-back wrote its
  act and then died silently, and the chain went on into c2 with max-facts
  still... (it was set back: the act went before the throw). I stopped my
  own chain by PID, fixed both (`-main` prints and exits 1; loadavg read
  with `Files/readAllLines`), and ran c1-back again (it replaced work's fact
  with the base text a second time). c2's first act had been sent; c2 is
  run again from the start, replacing work's fact with the same text.
- 20:09 c1-back again: declaration.clj equal to git; stamp.clj differs
  (c2's first act). Load 10.6.
- 20:09-20:25 Chain: c2 (pure 729/25, permission 73/2), c2-back (135
  same), c3 (pure 753/1: "the stamp's namespace gives one function"),
  c3-back (135 same), undo (retract in work hides the base: declaration.clj
  not made, `:a-part-without-text`), watch (both watches opened; changes
  pushed ~230-260 ms after the write). Load 10-13.
- 20:29 turns: act 47-93 ms, tree whole 5-10 s, one file 1.2-2.0 s (81
  reads), act-proof 7-14 s. Load 26 at the end.
- 20:29 Cases 1-3 started in sequence (`x1.b2.cases 1|2|3`). Load 30, 1 GB
  free: I do not start the second turn's runtime until memory frees.
- Wrote `runs/pass-d/RESULT.md` from `log.edn`.
- 20:29-20:59 Cases 1-3 (`x1.b2.cases 1|2|3`): limits 6/6 bytes and
  forms, change -> pure 748/6; store-keys bytes and forms equal, change ->
  pure 752/2; commands forms equal, bytes not (6,100 vs 6,188), whoami
  added as 7 facts, ran from the tree out of the store and printed the
  same hello as `who`. Load 5.6-30.
- 20:47 Orchestrator: memory limit 13.35 GiB for all; 8700 only when used
  < 8,000 MiB; additions-3 before stopping a runtime. Wrote base's index
  first (read only), then waited for the cases.
- 21:01 used 5,256 MiB: started 8700 from `trees/t0`. 21:02 second turn:
  112/112 accepted, 135/135 equal. My program did not keep the lane's id,
  so I ran the second turn again (same result) with the id kept and the
  index written. 21:03 stopped 8700 (by PID, my own process).
- 21:03 additions-3: work (62 acts) and model (14 acts) whole, base again
  (133 acts, index; the first summary had read the verdict under the wrong
  key). No secrets in the acts. `runs/log/2/LANES.md`.
- 21:04 Second set of turn times not run: load 6.6 at 21:04, and the
  window was "after 21:30"; I did not hold a 4 GB runtime idle for it.
- 21:04 Stopped my runtime on 8600 (by PID). The clean checkout at
  `scratch/b2/control` is a `git worktree` (metadata in `.git/worktrees`):
  left in place; `git worktree remove` it when no longer wanted.

# Builder 2's report (5 December 2026, 21:05 UTC)

All times are upper bounds taken under load (load average 6 to 30 on 4 cores).

**Cutter: done** (`src/x1/cut/clojure.clj`, usable 19:40). Of the 814 Clojure/EDN files at `26937a0e`, it cut 809 (99.4%) and gave nil for 5, all outside "kept" (rewrite-clj cannot read `byte/1` in 4 rig files, and 1 EDN file has an invalid keyword). It gave the same parts on a second run for all 814. 27,690 parts. 2 parts are over 65,536 bytes, both test-store fixture maps; the largest code form is `run!` at 64,053 bytes. `runs/cutter/RESULT.md`.

**Pass E sort: done.** "Kept source" has 1,226 forms (836 KB). Of the 1,160 definitions, 10.3% are values, computed values or tables (101 + 4 + 14) and 89.7% are computation. By bytes, computation is 76.5% of all and wiring 13.7%. Docstrings are 35.4% of all bytes. The wire's `words` sorts as a value, not a table. The full list of the 119 values, computed values and tables is in `runs/pass-e/RESULT.md`.

**Relations: done** (clj-kondo 2025.06.05). There are 30,133 `:uses` edges (70,109 uses) and 567 `:requires`, in `scratch/shared/edges.edn`. Over all of "kept", 59.0% of uses point outside it (60.4% if the 2,596 Java class uses are counted); from "kept source" alone it is 79.2%. The most-used definitions are `declaration/time-part` and `rows/place-key`, each used by 70 definitions. `runs/relations/RESULT.md`.

**Pass D, the loop: done** (`runs/pass-d/RESULT.md`).
- base holds "kept" (arm N): 112 of 112 acts accepted, 28,239 facts. The tree through [work base] matched git for 135 of 135 files.
- The five proofs gave the same counts on the tree from the store and on a clean checkout: 125, 754, 297, 75 and 292 passed, 0 failed.
- Change c1 (`max-facts` 300): pure-proof 748/6.
- Change c2 (`next-stamp` gives one more): pure 729/25, permission 73/2.
- Change c3 (a `defn` added): pure 753/1, because a proof counts the functions in the stamp namespace.
- After each set back, 135 of 135 matched git again.
- Undo: a retract in work hides base's text, so `declaration.clj` cannot be made. No act lets base show through again at one place.
- Watch: both watches opened, and a write arrived about 230 ms later.
- Time of a turn: the act takes 47–93 ms, the whole tree 5–10 s, one file 1.2–2.0 s (81 reads), act-proof 7–14 s (load 26).
- Eight awkward points are listed in the RESULT.

**Pass E, three cases: done** (`runs/pass-e/RESULT.md`, part 2).
- The six limits came back byte for byte and as forms. Changing one fact gave pure 748/6.
- `store-keys` came back byte for byte. Changing `written-again` gave pure 752/2.
- `commands` came back equal as forms but not as bytes (6,100 vs 6,188), because a line break inside an entry is not a fact.
- `whoami` was added as one act of 7 facts. Run from the tree brought out of the store, it printed the same hello as `who`.

**Second turn (Addition 2): done** (`runs/pass-d/RESULT.md` section 7, new).
- The runtime on 8700 started from the tree that came out of the store.
- The second store took "kept": 112 of 112 accepted.
- The second tree matched git for 135 of 135 files.
- The client library was loaded from the tree.
- It ran twice, because the first run did not keep its lane's id.
- 8700 was stopped at 21:03.

**Lanes kept as files (Addition 3): done.** `runs/log/2/` holds base and the second-turn lane as indexes, and work and model whole, all under 2 MB, with `LANES.md`. Nothing was refused and nothing held a secret. The first second-turn lane was not read back because its id was lost.

**Second set of turn times: not run.** The load was 6.6 at 21:04 and the window was "after 21:30". I stopped 8600 at 21:04 instead of holding 4 GB idle.

**Sections new since the RESULT you read:** pass D sections 7 and 8, and "Not done here". Pass E part 2 is entirely new.

**Walls and my errors:**
- A `finally (System/exit 0)` swallowed a throw after an act was sent. I fixed it and re-ran (notes, 20:07).
- The `pr-str` docstring escaping was fixed before any store run.
- The store's proofs do not cover `commands`.

**Files I made** (under `src/proposal/code-in-softland-2026-12-05/`):
- Code: `src/x1/cut/clojure.clj`, and under `src/x1/b2/`: `git.clj`, `cutter_check.clj`, `sort.clj`, `relations.clj`, `loop.clj`, `cases.clj`, `second.clj`, `logs.clj`, `proofs.sh`.
- `runs/cutter/{RESULT.md,summary.edn}`
- `runs/pass-e/{RESULT.md,sort.edn,summary.edn,data-forms.edn}`
- `runs/relations/{RESULT.md,summary.edn}`
- `runs/pass-d/{RESULT.md,log.edn,second-turn.edn,whoami-printed.txt}`
- `runs/log/2/` (4 `.gz` files, `LANES.md`, `summary-*.edn`)
- `runs/builder-2-notes.md`, `runs/builder-2-report.md`

**Outside the repository:** `scratch/b2/` (launchers, trees, proof logs, state) and `scratch/shared/edges.edn`. The clean checkout `scratch/b2/control` is a git worktree I left in place.

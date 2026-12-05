# Builder 8's notes (UTC, 5 December 2026)

- 21:58 Read the brief and common.md. Load 0.01. Started the runtime on
  8800 (`clojure -M:runtime -m softland.runtime.main serve --stand-in-google
  --first-person-email first@example.com --port 8800`), log in scratch b8.
- 21:58 `x1.b2.loop` fixes its scratch folder `B` to builder 2's
  (`scratchpad/b2`): its trees, home and logs would land there. Copied it to
  `src/x1/b8/loop.clj`; changed only the ns name, `B` and the default port.
  Nothing else differs (`diff`).
- 21:59 Runtime listening (~35 s). `setup`: 112/112 accepted, 28,239 facts,
  10.5 s. 22:00 `tree-0`: 135/135 equal to git, 3.5 s.
- 22:00 `turns` (load 2.41 before, 2.69 after): act 22-24 ms, tree 2.5-2.9
  s, one file 0.6-0.9 s, act-proof 2.3-2.6 s. The program takes the load
  once for the whole step, not per turn.
- 22:00-22:05 B: pure-proof 300 -> 748/6 7.0 s; 256 -> 754/0 7.6 s. The four
  alone on t0: act 1.6, pure 5.7, read-path-pure 272.7 (297/0), permission
  2.2 s.
- 22:05 C, first try: my script slurped `/proc/loadavg` -> "Invalid
  argument" (the wall builder 2 met). Read it with `Files/readAllLines`.
  A second try printed but piped the output away; a third, on a fresh copy
  of t0, kept it (`scratch/b8/c-run2.out`). Each try reloaded nothing kept.
  My timer for the reloads was read after the checks; the reload alone is by
  subtraction (written so in RESULT 6b).
- 22:06 Lanes as files (`x1.b8.logs`, a copy of `x1.b2.logs` pointed at b8):
  base 117 acts index, work 9 acts whole.
- 22:06 Stopped the runtime by PID (31025); `ps`: no java left.
  `scratchpad/b2/control` untouched.
- 22:07 Wrote `runs/pass-d/quiet.edn`, section 6b of `runs/pass-d/RESULT.md`,
  `runs/log/8/LANES.md`. pass D's `log.edn` has the setup, tree-0 and turns
  lines appended (port 8800, b8 paths).
- Wall: none that stopped a part. Finding: read-path-pure-proof is ~273 s
  quiet, not "tens of seconds".

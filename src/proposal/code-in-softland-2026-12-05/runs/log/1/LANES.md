# Builder 1's lanes, kept as files (5 December 2026, 20:39 UTC)

Runtime on port 8500 (in-process cluster, thrown away when it ends). Every lane was made by `:make-lane`, said by one agent (`experimenter`) of the stand-in person `first@example.com` (one sign-in), and written in by runs of that agent, each lent the lane by the agent. Read back by the agent, in pages of 100 acts (`bin/x1 keep-log`, `src/x1/keeplog.clj`); `lanes.edn` holds the same table as data, with the full ids of the writers.

Form: **index** = one line per act (stamp, act-id, answer whole, count of facts, SHA-256 of the facts' one text as read back, who); the facts can be made again from the commit. **whole** = each act as the read gave it, one EDN map a line, cut into numbered files below 2 MB.

Envelopes: no act holds a credential or token (the program's credential was searched for in every file: not found); the words "secret" and "token" that occur are in the repository's own source text. Nothing was left out. No real person's name or address occurs (searched: no e-mail address in any file).

| name (run) | id | builds on | marks | writers (acts) | acts | refused | form, files |
|---|---|---|---|---|---:|---:|---|
| pass-b-kept-cut-b (bin/x1 pass-b-kept) | `d54bd64d-ca09-8395-aa41-75c163d27d3d` | — | :file/path :part/name :part/of | :system 1, the agent 1, a run 112 | 114 | 0 | index: `pass-b-kept-cut-b.acts-index.edn.gz` |
| pass-b-all-cut-a (bin/x1 pass-b) | `420822db-cd9a-8711-a1b4-a15c85757c23` | — | :file/path | :system 1, the agent 1, a run 92 | 98 | 37 {:value-too-large 37} | index: `pass-b-all-cut-a.acts-index.edn.gz` |
| pass-b-text-cut-b (bin/x1 pass-b) | `0af724f7-41a3-8d7c-b16e-08bab5c2b9b1` | — | :file/path :part/name :part/of | :system 1, the agent 1, a run 1239 | 1241 | 0 | index: `pass-b-text-cut-b.acts-index.edn.gz` |
| pass-b-src-store-cut-b (bin/x1 pass-b (its acts whole also in runs/pass-b/acts-src-store-cut-b.edn.gz)) | `998b7a53-f843-8d98-a834-960fe70d543c` | — | :file/path :part/name :part/of | :system 1, the agent 1, a run 23 | 25 | 0 | index: `pass-b-src-store-cut-b.acts-index.edn.gz` |
| pass-b-text-cut-b-again (bin/x1 pass-b-rest) | `aeaa8b3e-8255-8267-9d8f-462feec786e4` | — | :file/path :part/name :part/of | :system 1, the agent 1, a run 1239 | 1241 | 0 | index: `pass-b-text-cut-b-again.acts-index.edn.gz` |
| pass-b-control-one-byte (bin/x1 pass-b-rest) | `0f6b552c-ef84-823c-8532-4ca44879b144` | pass-b-text-cut-b-again | :file/path :part/name :part/of | :system 1, the agent 1, a run 1 | 3 | 0 | whole: `pass-b-control-one-byte.acts.edn.gz` |
| pass-b-one-file-cut-a (bin/x1 pass-b-rest) | `3a7e1d7f-fa5c-8c45-bf87-1772c25a33ca` | — | :file/path | :system 1, the agent 1, a run 1 | 3 | 0 | whole: `pass-b-one-file-cut-a.acts.edn.gz` |
| pass-b-one-file-cut-b (bin/x1 pass-b-rest) | `700a9c9d-e58c-8c4f-b9ef-1688fb335e8a` | — | :file/path :part/name :part/of | :system 1, the agent 1, a run 1 | 3 | 0 | whole: `pass-b-one-file-cut-b.acts.edn.gz` |
| cut-c-1-kept (bin/x1 cut-c, first run 19:57) | `0b92fcdc-0156-8f9e-b4b3-d6dfb8863834` | — | :file/path :part/name :part/of | :system 1, the agent 1, a run 112 | 114 | 0 | index: `cut-c-1-kept.acts-index.edn.gz` |
| cut-c-1-edges (bin/x1 cut-c, first run 19:57) | `0439fb01-534a-8252-b5f4-9c112322f2c2` | cut-c-1-kept | :ref/from :ref/to | :system 1, the agent 1, a run 346 | 348 | 0 | index: `cut-c-1-edges.acts-index.edn.gz` |
| cut-c-2-kept (bin/x1 cut-c, second run 20:00) | `21f7761c-c652-87a4-8391-3d7ea64bf3e6` | — | :file/path :part/name :part/of | :system 1, the agent 1, a run 112 | 114 | 0 | index: `cut-c-2-kept.acts-index.edn.gz` |
| cut-c-2-edges (bin/x1 cut-c, second run 20:00) | `7bfde3b1-38ae-85c0-9361-ae84dc239661` | cut-c-2-kept | :ref/from :ref/to | :system 1, the agent 1, a run 361 | 363 | 0 | index: `cut-c-2-edges.acts-index.edn.gz` |
| pass-c-arm-n (bin/x1 pass-c n) | `d32fdc2d-5ffd-8cbe-b423-530a933fb699` | — | :commit/sha :file/path :part/name :part/of | :system 1, the agent 1, a run 256 | 258 | 0 | whole: `pass-c-arm-n.acts.edn.gz`, `pass-c-arm-n.acts.1.edn.gz`, `pass-c-arm-n.acts.2.edn.gz`, `pass-c-arm-n.acts.3.edn.gz`, `pass-c-arm-n.acts.4.edn.gz` |
| pass-c-arm-k-2 (bin/x1 pass-c k, second run) | `80fcd64c-0ae8-8403-8a0e-16bfaee767aa` | — | :commit/sha :file/path :part/name :part/of | :system 1, the agent 3, a run 331 | 335 | 0 | whole: `pass-c-arm-k-2.acts.edn.gz`, `pass-c-arm-k-2.acts.1.edn.gz`, `pass-c-arm-k-2.acts.2.edn.gz`, `pass-c-arm-k-2.acts.3.edn.gz`, `pass-c-arm-k-2.acts.4.edn.gz` |
| pass-c-arm-h (bin/x1 pass-c h) | `d5a5c453-578e-82b5-a7c5-2ea03d8d57b0` | — | :commit/sha :part/name | :system 1, the agent 1, a run 179 | 181 | 0 | whole: `pass-c-arm-h.acts.edn.gz`, `pass-c-arm-h.acts.1.edn.gz`, `pass-c-arm-h.acts.2.edn.gz`, `pass-c-arm-h.acts.3.edn.gz`, `pass-c-arm-h.acts.4.edn.gz` |
| probe-1a (scratch b1/probe/p.clj, first run) | `2ea23e3a-fcf3-84eb-ab9e-ab04135c0120` | — | :file/path :part/of | :system 1, the agent 1 | 2 | 0 | whole: `probe-1a.acts.edn.gz` |
| probe-1b (scratch b1/probe/p.clj, second run) | `28f5953e-5efb-8efa-ba7b-48585387b353` | — | :file/path :part/of | :system 1, the agent 1, a run 2 | 4 | 1 {:value-too-large 1} | whole: `probe-1b.acts.edn.gz` |
| probe-2-base (scratch b1/probe/p2.clj) | `c3f8a3bd-ac4b-8913-a20d-ec5c586695d9` | — | :file/path :part/name :part/of | :system 1, the agent 1, a run 1 | 3 | 0 | whole: `probe-2-base.acts.edn.gz` |
| probe-2-work (scratch b1/probe/p2.clj) | `4ca1aefa-4ab4-8e01-9c32-024251e02f43` | probe-2-base | :file/path :part/name :part/of | :system 1, the agent 1, a run 3 | 5 | 0 | whole: `probe-2-work.acts.edn.gz` |
| probe-6-arm-h-four-commits (scratch b1/probe/p6.clj) | `209ccf5d-e617-82fd-8cf1-459e3aef3ef4` | — | :commit/sha :part/name | :system 1, the agent 1, a run 7 | 9 | 0 | whole: `probe-6-arm-h-four-commits.acts.edn.gz` |

In pass-b-all-cut-a, 4 of the 37 refused acts are given with their answer and no act ("a run 92" counts only acts given whole): the gate keeps again a refused act only up to 256 KiB (`max-kept-weight-with-no-standing`), and these four were larger; their index lines hold the read's word for why. Their facts were each one file's `:file/text`, as the act log in `runs/pass-b/RESULT.md` says.

Words in place of acts: none; every lane listed was read back whole, in pages of 100.

Not kept, because their ids were not written down and no read lists a party's lanes (`:held` reads one named lane): arm K's first lane of pass C (19:51), arm N's first try (killed at 45 commits, 20:04), the two lanes of probe 3 (scratch `b1/probe/p3.clj`). The own lane of the agent was not written in.

Runtime on port 8500 stopped at 20:39:27 UTC, at the orchestrator's word (the process only; nothing deleted). The reads above were all done before that word arrived. Beside them, the program's own per-act logs of pass B's imports (lane, act uuid, count and bytes of facts, SHA-256 of the facts as sent, the answer whole) are copied into `own-logs/` as sent, gzipped.

# Builder 3's lanes on port 8900: none could be read back

Written 20:40 UTC, 5 December 2026, for additions-3.

**No lane of mine could be read back, so no `.acts.edn.gz` or
`.acts-index.edn.gz` file is here.** At 20:36 UTC a connection to
`http://localhost:8900` gave `{:could-not :reach-the-runtime, :threw
"java.net.ConnectException"}` and `curl` gave no answer (code 000). No process
`softland.runtime.main serve --port 8900` was left; the runtimes on 8500 and
8600 were. The runtime's log (`scratchpad/b3/runtime.log`) ends with its
start lines and says nothing more. The kernel log says (ran, `dmesg`): "Memory
cgroup out of memory: Killed process 14608 (java) total-vm:12162916kB,
anon-rss:2965436kB", at uptime 4861 s, which is about 20:32 UTC. That this
was the runtime on 8900 is my reading: it is the one runtime that is gone,
and its size (about 3 GB) is a runtime's. My own REPL JVM (1.5 GB at most) had been
stopped at 20:17. The store was in memory (Rama's in-process cluster), so
every lane below, and builder 5's lanes on the same runtime, are gone.

What is kept instead (not the store's line of acts): `runs/two-writers/runs.edn`
and `runs-r2-first.edn` hold each writer's act as my program sent it (facts,
`:replaces`, `:based-on`, act-id) and the answer the runtime gave it, and the
third writer's answer. Not kept anywhere: the making acts, the lends, and the
64 acts of each `base` import (their answers were counted, 64 accepted each
time, and not written out). The import's facts can be made again from git at
`26937a0e` (src-store, test-store, deps.edn, cut B, arm K, 60 files).

Who wrote: one sign-in, the agent "experimenter" of the stand-in person
`first@example.com`; its runs: a reader run (made each lane, lent to it), R1,
R2, and "third" (S-held only). Each lane but `base` builds on `base` and marks
`:file/path :part/of :part/name`; `base` builds on nothing and marks the same.
Stamps below are from the answers my program got; the stamps before them
(making act, lends) are my inference from the gaps, not read: S-fresh 0–3
(make, lend to the reader, R1, R2), S-held 0–4 (and the third), L 0–2.

| Lane (name in my runs) | id | acts (seen / inferred) | refused | file |
|---|---|---|---|---|
| base, part 1 | 6b577241-1bd2-8b16-b34d-d17fdbec8afb | 64 import + making + lends | 0 of the 64 | none: lost |
| base, part 2 | not recorded (the REPL that held it was stopped) | 64 import + making + lends | 0 of the 64 | none: lost |
| case 1 S-fresh, try (19:57) | 5cea5a17-42ae-89d4-af8c-6de0ece47ada | R1@4, R2@5 accepted | 0 | none: lost |
| once: act naming base's fact | 32ceb41f-837a-86c8-96c8-cc75272b87a6 | R1@3 | 1 `:replaced-fact-not-current` | none: lost |
| case 1 s-fresh shared (part 1) | 4621e684-2788-8b8b-824b-5f87eeb99387 | r1=accepted@4, r2=accepted@5 | 0 | none: lost |
| case 1 s-held shared (part 1) | bfe8b7ea-67f5-8038-a244-63e8b8334884 | r1=accepted@6, r2=accepted@7, third=accepted@5 | 0 | none: lost |
| case 1 L l1 (part 1) | 75716170-1fb5-85a8-919c-c67c553a0817 | r1=accepted@3 | 0 | none: lost |
| case 1 L l2 (part 1) | 7da548af-ddb6-8c6f-9cb9-ea679e34362f | r2=accepted@3 | 0 | none: lost |
| case 2 s-fresh shared (part 1) | a235fe32-4e20-8c8e-83f8-27c419747970 | r1=accepted@4, r2=accepted@5 | 0 | none: lost |
| case 2 s-held shared (part 1) | 5e4fc8ec-956e-89da-a23d-262a8062fdba | r1=accepted@6, r2=refused :replaced-fact-not-current@7, third=accepted@5 | 1 | none: lost |
| case 2 L l1 (part 1) | c1ad655b-16c5-87b8-b1b3-f821d8bfaf83 | r1=accepted@3 | 0 | none: lost |
| case 2 L l2 (part 1) | effaad42-43dc-8e48-af41-e3af37337d71 | r2=accepted@3 | 0 | none: lost |
| case 3 s-fresh shared (part 1) | 1c70ee7d-c8dd-87cc-8879-45223265d9c4 | r1=accepted@4, r2=accepted@5 | 0 | none: lost |
| case 3 L l1 (part 1) | f056259c-6439-87e7-914d-359cd66b59ca | r1=accepted@3 | 0 | none: lost |
| case 3 L l2 (part 1) | 67118c9e-f5ca-80f0-bf1d-1626105f2bd3 | r2=accepted@3 | 0 | none: lost |
| case 4 s-fresh shared (part 1) | 75133715-ffdb-803c-8e1f-4d1e638e6193 | r1=accepted@4, r2=accepted@5 | 0 | none: lost |
| case 4 s-held shared (part 1) | 4b25d48d-65cb-8f3b-b428-667b9aeb1840 | r1=accepted@6, r2=accepted@7, third=accepted@5 | 0 | none: lost |
| case 4 L l1 (part 1) | 5234bb65-adf7-8dc9-8d4f-9a70df83c5ed | r1=accepted@3 | 0 | none: lost |
| case 4 L l2 (part 1) | b9446785-9bbe-8db2-ba32-9ab317a8d08d | r2=accepted@3 | 0 | none: lost |
| case 5 s-fresh shared (part 1) | 95f0851b-86bb-8615-85c3-648c0351ca96 | r1=accepted@4, r2=accepted@5 | 0 | none: lost |
| case 5 s-held shared (part 1) | 3344adc5-15b3-8793-962f-02ca2b7af9ea | r1=accepted@6, r2=accepted@7, third=accepted@5 | 0 | none: lost |
| case 5 L l1 (part 1) | 1feeeafe-30d3-8dd0-9f57-8b37b4116377 | r1=accepted@3 | 0 | none: lost |
| case 5 L l2 (part 1) | 94a11abf-296b-8cf2-940b-6a59b28a12ff | r2=accepted@3 | 0 | none: lost |
| case 6 s-fresh shared (part 1) | 25ad3bf0-14d6-81fc-985e-6fca2b3f3d38 | r1=accepted@4, r2=accepted@5 | 0 | none: lost |
| case 6 s-held shared (part 1) | 57318aef-18d5-8b88-88e3-395f2654af9b | r1=accepted@6, r2=accepted@7, third=accepted@5 | 0 | none: lost |
| case 6 L l1 (part 1) | be3b5472-88b2-8331-aef0-0b965f542cd4 | r1=accepted@3 | 0 | none: lost |
| case 6 L l2 (part 1) | 1ac5a2f7-4224-88f3-b925-6d527bdaf1eb | r2=accepted@3 | 0 | none: lost |
| case 2 s-fresh shared (part 2, R2 first) | f474416c-1617-8dc2-a845-9fe1563dfa14 | r1=accepted@5, r2=accepted@4 | 0 | none: lost |
| case 2 s-held shared (part 2, R2 first) | bd8092e4-37f0-8a44-8ef5-fdc98a313be3 | r1=refused :replaced-fact-not-current@7, r2=accepted@6, third=accepted@5 | 1 | none: lost |
| case 3 s-fresh shared (part 2, R2 first) | 37c9ab1b-1156-8733-b408-16a27793caef | r1=accepted@5, r2=accepted@4 | 0 | none: lost |
| case 6 s-fresh shared (part 2, R2 first) | fa3769f8-56e6-823a-a36c-556ca888856e | r1=accepted@5, r2=accepted@4 | 0 | none: lost |
| case 6 s-held shared (part 2, R2 first) | 7ec5b8d1-0c15-8250-821d-89c03a953501 | r1=refused :replaced-fact-not-current@7, r2=accepted@6, third=accepted@5 | 1 | none: lost |

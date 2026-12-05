# Pass B: in and back out — done

Run 5 December 2026, 19:43 to 19:57 UTC, on this machine, against one
runtime on Rama's in-process cluster (port 8500), as the run of an agent of a
stand-in person. Every number below is from a run; every time is of one run
on this machine, an in-process cluster, with other builders' JVMs running
beside it. Made again (repository root, runtime up on 8500):

```sh
bin=src/proposal/code-in-softland-2026-12-05/bin/x1
$bin pass-b-kept   # "kept", cut B                      -> kept-cut-b.edn
$bin pass-b        # "all" cut A, "text" cut B, src-store cut B with its acts,
                   # control 1 (it then stopped: a bug of mine in control 2)
$bin pass-b-rest   # "text" cut B again, control 2, one-file.edn
```

"Comes back" means: `project!` made the file from range reads of the lane
alone (it is given the lane's id and nothing else), and git's id of the made
bytes (`blob <n>\0` + bytes, SHA-1) equals the id in `git ls-tree -r` at
`26937a0e`. Ids are arm K. Lanes mark: cut A `:file/path`; cut B
`:file/path :part/of :part/name`.

## Cut A over "all" (3,868 files) — `all-cut-a.edn`

| kind | files | come back | not | why not |
|---|---:|---:|---:|---|
| Clojure | 590 | 556 | 34 | refused by the gate, `:value-too-large` |
| EDN | 224 | 221 | 3 | refused by the gate, `:value-too-large` |
| markdown | 1,918 | 1,800 | 118 | the declaration's check in the program, `:value-too-large`, not sent |
| other text | 819 | 719 | 100 | the same, not sent |
| not text | 317 | 0 | 317 | no `:file/text`: cut A has no form for bytes |
| all | 3,868 | 3,296 | 572 | |

96 acts sent: 59 accepted, 37 refused, every refusal `:value-too-large`
(each a Clojure or EDN file's `:file/text` alone in its act, so that nothing
else fell with it). 14,937 facts sent, 14,900 taken. 218 values checked in
the program and not sent, each `:value-too-large`. Bytes that came back:
41,260,436 of 230,255,243 (17.9%), the census's number. Times: cut and pack
with git reads 30 s; project 11 s of reads (16 range reads, 14,900 places).

## Cut B over "text" (3,551 files) — `text-cut-b.edn`

3,551 of 3,551 come back byte for byte (Clojure 590, EDN 224, markdown
1,918, other 819; 116,546,110 bytes). 59,752 parts; 315,118 facts in 1,239
acts, all accepted. Cutters: builder 2's Clojure cutter 809 files, markdown
1,918, lines 824 (5 Clojure and EDN files that builder 2's cutter gave nil
for fell back to lines: four of the rig, one EDN of first-maker). Parts over
the limit on one value, cut further into `:chunk`: listed in
`text-cut-b.edn`, `:parts-over-limit` (all outside "kept" but the two below;
the largest a markdown section of 1,633,117 bytes and a `.cpuprofile` run of
lines of 9,455,204). Times: cut and pack 27 s, send 75 s, project 38 s of
reads (80 range reads: the read path called 4 of the 16 first ranges too
large and they were cut again) and 3 s of writing. A second import of the
same, run beside pass C (`text-cut-b-again.edn`): the same counts, 3,551
back.

## "kept", cut B — `kept-cut-b.edn`

135 of 135 come back; 6,097 parts, 28,239 facts, 112 acts, all accepted;
96 files cut by builder 2's cutter, none fell back. Two parts over the limit,
both one form each: `test-store/.../run_again_fixture/acts.edn` (125,682
bytes) and `tables.edn` (379,123), chunked. The 13 Clojure files of "kept"
that are over the limit as one value (pass A) are each cut into forms that
fit.

## src-store, cut B, its acts kept — `acts-src-store-cut-b.edn.gz`

41 files, 1,216 parts, 5,750 facts, 23 acts, all accepted; 41 of 41 back.
The acts whole, one EDN map per line: `{:act-id :lane :facts :answer}`
(316 KB gzipped). The log of every act of every import (lane, act uuid,
count and bytes of its facts, SHA-256 of the facts' one text, the answer
whole) is in scratch: `b1/pass-b/*-acts.log.edn` (the text one 588 KB).

## Controls — `controls.edn`, `control-one-byte.edn`

1. The cutter run twice over "text" gives the same facts: the SHA-256 of
   the one text of all 315,118 facts is `5d49fa63…c0129` both times.
2. One byte changed on purpose (`d` → `e` at offset 1 of the `defn` part of
   `src-store/softland/store/gate/stamp.clj`) in a second lane that builds
   on the "text" lane, projected through `[second text]`: 3,550 the same, 1
   differs, and it is that file. 0 missing, 0 extra.

## One file — `one-file.edn`

`src-store/softland/store/gate/stamp.clj`: its text, and under cut A and cut
B the facts that it became, the answers, and a read of each of its things
(the file, its four parts), whole.

## What the store refused, and its words

- Gate: `:value-too-large`, 37 times, all cut A, all files over 65,536
  bytes as one value.
- The wire, before any gate (found in a probe, not in this pass): a value
  whose text holds a run of more than 65,536 characters with no whitespace
  or EDN delimiter cannot be sent: the library refuses the frame,
  `{:could-not :read-the-frame :why :a-token-too-long}`
  (`softland.wire.frame/max-token-chars`). No file of the subject met it:
  the import checks each value for it and counted none.
- The read path: a range of more than 20,000 places gives a word in place
  of an answer; the program cut such a range in 16 (read in source; met 4
  times in the "text" projection, counted as reads, not as refusals).

## Judged, not run

The number "comes back byte for byte" is close to true by construction for
a cut that tiles text: what it shows is that the store gave back every value
as it was given (no Unicode, line-end or escape lost over the wire and the
store, 116 MB of text), and that a reader with only a lane's id can find
every file by range reads. What it costs is the place of truth: a file over
64 KiB cannot be one value, and 15% of the files, 82% of the bytes, are.

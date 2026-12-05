# Builder 1's report (5 December 2026, 20:36 UTC)

One runtime, port 8500, in-process cluster; times are one run here. Details
in each RESULT.md; forks and mistakes in builder-1-notes.md.

**Core** — done, CORE-READY.md written at 19:44 after "kept" came back
(second run, one part replaced, a part added, one file out: added 19:45;
`adopt-lane!` 20:35). Sign-in, lane, run and lend from Clojure; range paging
for whole lanes (16 UUID ranges, cut again when over 20,000 places).

**Pass A** — done. 3,868 files; 3,551 text; 3,296 fit as one value (85.2% of
files, 17.9% of bytes). Differs from the orchestrator's 3,283 / 330 by git's
13 symlinks (text blobs in git; not text in the working tree).

**Pass B** — done. Cut A over "all": 3,296 back byte for byte; 37 Clojure/EDN
refused by the gate `:value-too-large`; 218 others checked in the program and
not sent; 317 not text (no form for bytes). Cut B over "text": 3,551 of
3,551 back; 59,752 parts, 315,118 facts, 1,239 acts, all accepted. "kept":
135/135. Controls: cutter twice -> same SHA-256; one byte changed in a second
lane -> exactly that one file differs (3,550 same). Acts of src-store kept
(gz, 316 KB); one-file.edn for stamp.clj.
Walls: the wire refuses a frame with a run of >65,536 non-space characters
(`:a-token-too-long`) before any gate (probe; no subject file met it).

**Cut C** — done. 30,700 edges joined (after a fix: the cutter's gap begins
on the row where a form ends). 30,653 edge things, 91,959 facts, 361 acts.
q1 (who uses next-stamp: 4) and q2 (what send-acts uses: 29) equal the edges
file exactly, 16 and 41 reads, 0.3 s and 0.7 s. q3 (unused src-store
definitions): 20 by the store vs 13 by the file; the 7 extra each have a
`(declare …)` form: a function in two top-level forms is two parts, and the
row joins the edge to the declare. 1,043 reads, 18 s: no read gives "what
nothing points at".

**Pass C** — done, arms K, N and H (97 commits, c70bc34..26937a0e). All
checks (4 commits per arm) equal git byte for byte; H's by reads alone of
past commits. No act refused. Facts N 47,748 / K 67,835 / H 25,386; median
per commit 99 / 148 / 72 (guess "<=30": no); commits over one act 40/46/31.
085bca4a (13 moves): N 3,689 vs K 199 facts (18.5x; guess ">20x": no).
K costs more than N: 25,930 `:part/order` and 2,979 `:part/of` replacements,
because the "equal text anywhere" rung hands gaps (identical text) to the
first unclaimed old gap, across files too (run offline, judged). H: 8,098
parts written, 58,554 met again; 67,858 reads (a read before each write).
Fold from acts by stamp alone: N and K both 34/34 at f33177cb.
Walls: a read of 1,000 acts of the K lane -> `{:could-not :reach-the-store
:threw CallbackException}`; pages of 100 work. A lane whose id was not
written down cannot be found again (`:held` needs a named lane).
Matcher sample (addition E): matcher-sample{,-rungs}.edn, 200 rows; the
offline matcher equals the store replay's fact counts, 97/97 commits.

**Mistakes of mine** (notes): a pool deadlock, a lane id for a lane map,
K's lane id unwritten before its fold threw (K rerun, identical counts).

**Files** (in src/proposal/code-in-softland-2026-12-05/): bin/x1;
src/CORE-READY.md; src/x1/{main,core,line,cut,git,passc,cutc}.clj;
runs/builder-1-{notes,report}.md; runs/pass-a/ (RESULT, census.edn,
files.tsv); runs/pass-b/ (RESULT, 5 summaries, controls, one-file, acts gz);
runs/cut-c/ (RESULT, cut-c.edn); runs/pass-c/ (RESULT, summary, commits.tsv,
arm-{k,n,h}-{commits,summary}.edn, fold-k, arm-k-replaced-by-key,
matcher-sample{,-rungs}.edn). Scratch: /tmp/claude-0/s/224808294213/
scratchpad/b1/. My runtime on 8500 is still up.

## The night's acts as files (20:39 UTC)

`bin/x1 keep-log` read 20 lanes back as the agent, 100 acts a page, into
`runs/log/1/` (33 files, each under 2 MB, 26 MB in all; `LANES.md`, `lanes.edn`).
Index form: pass B's 5 imports, cut C's 4 lanes. Whole: pass C arms N, K
(second run), H (5 numbered files each), the control lane, the two one-file
lanes, 5 probe lanes. Every lane read back; no word in place of acts. 4
refused cut-A acts come with `{:no-thing :too-heavy}` (over 256 KiB). Not
kept (ids never written): arm K's first lane, arm N's first try, probe 3's
two lanes. No credential or e-mail address in any file. Runtime 8500 stopped 20:39:27 UTC.

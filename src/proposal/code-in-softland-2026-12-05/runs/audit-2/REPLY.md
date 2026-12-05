# The second audit of the numbers: the builder's reply, as it came

Set at 23:38 UTC on 5 December 2026 from [the brief](../../briefs/auditor-2.md), read-only. It came back at 23:42. What
the session checked and changed is in the notebook, "The second audit of the numbers". The line numbers are the
builder's, as the files stood when it read them.

A. MISMATCH
1. REPORT.md 791–792: "The session read it only at 22:56". LOG.md's entry on reading the proofs' page and its "a few seconds" is at 22:58 (LOG.md 1830, "## 22:58 The slow proof against its own page (guess 28), before the run"). LOG.md's 22:56 entry (1788) is the audit of the numbers.
2. REPORT.md 1947: "(the notebook, 21:02)", about the session rewriting its unpushed commits. The notebook has that entry at 21:04 (LOG.md 851, "## 21:04 Sid allows the push; the session's own commits are made fit for it first"). LOG.md has no 21:02 entry.
3. The three documents disagree on the subject's time in guess 28's result. REPORT.md 1367, row 28, says "31 to 252 s". page/content.py 616, G(28), says "31 s to 252 s". LOG.md 2051 judges the same line "held (31 to 258 s)", and its table at 2037 gives the subject as 258. Both numbers are real runs: 252 in slow-proof-history.txt line 22, 258 in slow-proof-times.txt line 42 (WALL 258.3). But the guess's result is stated differently in the report and page than in the notebook.
4. LOG.md 1994: "`lane-rights` is in four files of the read path's source from e7f1f6c on". LOG.md 2171–2172 says the same of 7f75eee: "four files of the read path there". Git (`git grep -l lane-rights <c> -- src-store`) finds it in 6 files of src-store at both 7f75eee and e7f1f6c. Five of them are the read path: read_path.clj, read_path/acts.clj, read_path/answer.clj, read_path/lanes.clj, read_path/sources.clj. The sixth is module/door_reads.clj. "Four" holds only if read_path.clj is left out. The "none before" part holds: 0 files at ca33cd0.
5. Not a number, but a stated fact that git contradicts. LOG.md 2173 says e7f1f6c "changes files under test-store only", and LOG.md 2234 repeats it. `git show --stat e7f1f6c` also changes src-command/softland/command/main.clj, src-runtime/softland/runtime/seam.clj, src-runtime/softland/runtime/sign_in.clj, src-server/softland/server/sign_in.clj and files under test-runtime. It changes nothing under src-store. REPORT.md and the page do not repeat the claim.

B. NOT FOUND
1. LOG.md 1793–1794: "about 330 numbers in the report and about 420 on the page", and "seven things". This is the first auditor's own reply, and it is not kept. I looked in runs/ and briefs/ (briefs/auditor.md is the brief, not the reply). The seven findings in the table at 1799–1807 do match their sources where I checked them: runs/change-rate/RESULT.md 305, 327 and 329 (31.8%, 37.6%, 39.6%); 145 (store-keys tied in sixth place at 16); quiet.edn line 1 (1.6–3.1); `git ls-tree -r 26937a0e` (22 entries of mode 100755, 13 of mode 120000).
2. LOG.md 1790 and 1816: the times "22:42" and "22:46" at which the builder and the reader were set. Neither time is in briefs/auditor.md or briefs/paper-reader.md, and no other kept file has them.
3. LOG.md 1924: the flight recorder takes "a sample of each running Java thread about every 10 to 20 ms". Nothing kept states the recorder's setting. The run itself gives 15.7 ms (265 s / 16,883 samples, slow-proof-profile.txt lines 4 and 10).
4. LOG.md 2089–2091: "found no frame of Softland's in 68% of the stacks", "five frames", "the deepest has 241 frames". These are found only in the docstring of runs/pass-d/slow_proof_profile.py, lines 40–42. They are not in the profile output, and the first output is said not to be kept. I list them so you know the only source is that comment.

C. ARITHMETIC
1. REPORT.md 1367 (row 28) and page/content.py 616 (G(28)): "the step is five days earlier". The guess put the largest step at 2 December: e6f756a, 02 Dec 14:53. The run puts it between ca33cd0 (27 Nov 20:16) and e7f1f6c (28 Nov 03:54); slow-proof-history.txt lines 17–18 and 101–102. From 28 November to 2 December is four days (about 4.5 days from e7f1f6c to e6f756a). It only reaches about five days if counted from ca33cd0 on 27 Nov at 20:16.

Everything else I checked agrees with its source. That includes:
- the history table and the worlds, seconds, ms-per-world and ratios (5.2, 12.6, 4.8)
- the dates and times of all commits, 24 commits in ca33cd0..e7f1f6c with e7f1f6c the only one to touch the proof, 7 on the first-parent line, act/covers at the six commits
- the sampler's shares (69.7, 30.1, 0.1, 9.4/1,592, 11.1, 58.7, 5.2/608 of 11,774, 4,580/27.1/38.9, 81.8, 11.6, 14.7, 26.4, 9.7, 20.9, 0.3, 40.5, 5.1, 13.0, 73.4, 5.6, 74.7/65.7/63.9, 18.1)
- the judge's run (240, 218, 22, 204 s, 220 s, exit 1) and the nine proof runs (51/292/511 checks, 3–4 s, 48–51 s, 86–93 s, 256/257)
- 15 namespaces loaded, of which 13 source files; 13 of 48; 47 of 96; 32 of 76
- 272.7, 258, 246 of 258, 1.6/5.7/2.2, the figure of the other 18 tests (218 checks, 1.1 s, 1.9 s)
- 4 s against 9 s and 6.6 s, 34 pages, the README line 491 and the review's row 16
- the loads (1.0–2.2, 1.2–1.3), 20:32, 20:40, 7 in the procedure and 22 in the notebook, and the guess wording of rows 24–29 against LOG.md

Note: REPORT.md changed while I was reading it (line numbers moved by 4 near the end). The line numbers above are as of my last read.

Roughly how many numbers I checked: REPORT.md about 190, LOG.md about 260, page/content.py about 130. I went through every named passage; none were left out.

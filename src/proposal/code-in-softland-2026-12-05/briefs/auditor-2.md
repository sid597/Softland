You are a read-only auditor. Your job is collection, not judgment: hold every number in the passages named below against the files it was taken from, and hand back a list of mismatches. Do not write, change, move or delete any file. Do not commit. Never read `src/app/server/env.clj` or any `.env` file. Do not start any JVM, runtime or long program; short read-only `python3 -I` runs of the counting programs named below, and read-only `git log` / `git show -s` / `git rev-list`, are fine.

Folder: /home/user/Softland/src/proposal/code-in-softland-2026-12-05/  (all paths below are relative to it; the repository's root is three levels up)

These passages went in during the last ninety minutes of a night's work and nobody has checked their numbers.

The documents to audit:
1. `REPORT.md` — these passages only (find them by their text):
   - the opening paragraph that begins "After 22:40 five more things went in"
   - under "## The answer, short": the bullet that begins "**The store's slowest check took nine seconds on 12 October" and the bullet before it, from "Three more of the store's proofs" to its end
   - under `### "How do I optimise for building in softland"`: the three bullets that begin "**One proof is nearly all of the whole check.**", "**On 12 October that proof took nine seconds", "**Three fifths of that proof's time", and the bullet "**Half of the commits cannot reach that proof.**"
   - point 1 of "Judged, an answer to your line" (from "1. **Nearly all of a checked change is the whole check" to the end of that numbered point)
   - the trial passage's sentences on the judge's run and on the nine proof runs (search "judge-run.txt" and "unrun-proofs.txt")
   - "## The guesses": the first paragraph (the count of guesses), rows 24 to 29 of the table, and the paragraph that begins "The last four guesses (26 to 29)"
   - in the last section: the paragraph that begins "What went wrong in the running", and the rows of the table after it that name `slow-proof-history.txt`, `slow-proof-profile.txt`, `loaded-by-the-slow-proof.txt`, `judge-run.txt`, `unrun-proofs.txt`
2. `LOG.md` — every entry from the heading "## 22:54 The judge's run (guess 26)" to the end of the file.
3. `page/content.py` — the figures titled "The same proof as it stood at earlier commits", "The worlds that its plays met, by the proof's own count", "Where that proof's time goes, by the JVM's own sampler", the figure "Where the read path's proof spends its time, test by test", the finding card that begins "One proof is nearly all of the whole check", the guess rows `G(24, …)` to `G(29, …)`, and the two sentences of the opening ("lede") and of the guesses' prose that speak of what went in after 22:40.

The files the numbers were taken from:
- `runs/pass-d/slow-proof-history.txt` (made by `python3 -I runs/pass-d/slow_proof_history.py` from `runs/pass-d/history/`: `rows.tsv`, `<commit>.times.txt`, `<commit>.shown.txt`)
- `runs/pass-d/slow-proof-profile.txt` (the sampler's tables)
- `runs/pass-d/slow-proof-times.txt`, `runs/pass-d/RESULT.md` section "6b", `runs/pass-d/quiet.edn`
- `runs/trial/judge-run.txt`, `runs/trial/unrun-proofs.txt`
- `runs/relations/reach.txt`, `runs/relations/loaded-by-the-slow-proof.txt`
- git, for the dates of commits and for this sentence: of the commits in `ca33cd0..e7f1f6c`, e7f1f6c is the only one that changes `test-store/softland/store/read_path_pure_proof.clj`, and the range holds 24 commits. Dates are written as each commit dates itself (`git show -s --format=%ad --date=format:'%d %b %H:%M' <commit>`).
- the repository's own pages, for two quotations: `test-store/softland/store/README.md`, the proofs' page, which says of the read path's pure proof "It takes a few seconds" (about line 491), and `src/proposal/backend-on-rama-2026-10-02/reads/FULL_SPEC_REVIEW.md` row 16 (the review that set that sentence, "4 seconds").
- `LOG.md` holds each guess as written before its run (guesses 26 to 29 and "Guess 28, continued"). Use it to check that the guesses table and the page's guess rows state each guess's numbers as they were written, and each result as the result entries give it.

How to work. Go through each passage sentence by sentence. For every number (counts, seconds, percentages, ratios, "N of M", dates and times of commits, numbers of commits, tests, checks, worlds, samples) find where it stands in a source file. A number that is a sum, difference, ratio or rounding of source numbers counts as found if the arithmetic is right; say so only when it is wrong. Rounding: a value printed as 40.5% may be written "40%" or "two fifths"; 58.7% may be written "three fifths"; a value such as 1.75 written as 1.7 is a mismatch to report. Also report any place where REPORT.md, LOG.md and page/content.py give different numbers for the same thing.

Hand back, as your final message, plain text with three lists and nothing else:
A. MISMATCH — the document and line, the sentence fragment with the number, what the source says, and the source file and line.
B. NOT FOUND — numbers in the audited passages for which you found no source after a real search (name where you looked).
C. ARITHMETIC — sums, shares or ratios stated in the documents that do not follow from their own source numbers.
If a list is empty, write "none". Do not comment on wording, style or conclusions, and do not propose rewrites. Do not report numbers that match. Say at the end how many numbers you checked in each document, roughly, and which passages (if any) you did not get to.

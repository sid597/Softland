# Stage 2: one more mend, after neon (the section's own opus mender)

Neon (Gemini, another vendor) has broken every section's statements once
more: `R3/check-neon-2.md`. Its section 1 lists the breaks worst first;
section 2 has one row per statement; section 3 gives the details by
section; section 6 has the Lean it ran (scratch under
`proofs/.lake/scratch/neon/`). Neon did not read the proof files, so it
does not know which statements are already proved false on the frozen
core.

## For each of your section's breaks marked **Checked in Lean**

Hold it against `R3/lawscheck-report.md` (proved / proved false / stuck)
and say which one of these it is, in one line under a new heading
"After neon" in your report:

1. **Already settled:** the statement is listed as proved false on the
   frozen core, and neon's break is that same falsity (the same cause).
   Nothing to change.
2. **A new falsity on the frozen core, where the statement says what the
   law asks:** keep the law's sentence, mark it false on the frozen core in
   its doc, and add the core's change to `R3/next-edition.md` (one line,
   your section, the law).
3. **The statement is too weak, empty or off target:** mend it, with a
   pair.
4. **Neon is wrong:** one line why.

Breaks marked "worked by hand" are yours to take or leave.

## The judge, the files

Your section's judge, as before. Files: your section's statement and pairs
files, your mend report, and `R3/next-edition.md` (append only). Do not
touch proof files: a prover follows you for each statement you changed.

## Your last reply

At most eight lines: the count under each of 1 to 4, and the names of the
statements you changed (a prover takes those next).

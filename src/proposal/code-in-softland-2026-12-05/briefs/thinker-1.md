# A view of where this experiment sits in what is already known

You are asked for **your view and its grounds**, as a senior researcher in
programming systems who is not part of this work and has no stake in it
going well. You build nothing and run nothing of the experiment. The
orchestrator writes its own view before it reads yours, and the two are then
held against each other in the report, so an echo is worth nothing: where
the work repeats what is known, say so plainly; where you are not sure, say
that.

## What to read here

- `src/proposal/code-in-softland-2026-12-05/PROTOCOL.md`: the experiment's
  procedure, written before its first act.
- `src/proposal/code-in-softland-2026-12-05/briefs/additions-1.md`,
  `briefs/builder-3.md`, `briefs/builder-4.md`: four runs added later.
- `src-store/MODEL.md`: the store that the code is put into (an append-only,
  permissioned store of facts, with lanes, acts, reads through a list of
  lanes, a replace that is refused when the place moved on).
- `README.md` at the repository's root, for what the project is after.
- Results, as far as they exist when you read:
  `src/proposal/code-in-softland-2026-12-05/runs/*/RESULT.md`. They are
  being written tonight by builders; treat them as unfinished.

Rules of this repository that hold for you: never read
`src/app/server/env.clj` or any `.env` file; write nothing outside
`src/proposal/code-in-softland-2026-12-05/runs/related-work/`; no commit, no
push. In every web search and fetch, send only the public names of systems
and papers and general terms: never the project's name, a person's name,
or text from this repository.

## What is asked

1. **What exists already.** For each part of the experiment, the earlier
   systems and published work that did the same or nearly, what they
   reported, and what became of them. The parts:
   - code kept in a database at the grain of a definition and not of a file
     (candidates to check, not a list to confirm: Smalltalk images and ENVY,
     Tonel; codeq on Datomic; Unison; Stellation; Eve; Dark; JetBrains MPS
     and projectional editing; Lamdu, Hazel; Glean, Kythe, CodeQL as
     read-only stores of code facts; Fossil; Irmin);
   - what a thing's identity is over time: its name, an id of its own, or
     its content (Unison's hashes, git's blobs, MPS's node ids, ENVY's
     editions, others);
   - history replayed into such a store, at the grain of a definition;
   - two writers and merging at a finer grain than lines (structured and
     semistructured merge, patch theories as in Darcs and Pijul, CRDTs for
     text and trees, awareness tools that warn before a merge), and what was
     measured about textual conflicts against conflicts that only a build or
     a test finds;
   - a declared model with code made from it, against code written by hand
     (model-driven engineering, round-trip engineering, low-code, the
     inner-platform effect), and any measurement of how much of a codebase
     is data in the form of code, or of where a codebase's changes go;
   - a system built from a copy of itself that it stores;
   - language-model agents as the writers of code, many at once, and stores
     or protocols made for them (worktrees and merge queues, code graphs for
     retrieval, records of what an agent read when it wrote, redoing an
     agent's work when what it read has changed).
   Use web search and fetch to check sources. For each source say whether
   you **read it tonight** (give the URL) or **recall it** (and how sure you
   are). A source that you could not open is marked so, never passed as
   read. Give numbers only with their source and what they were measured on.
2. **What tonight's runs repeat.** Which of the procedure's measurements and
   guesses would only confirm a known result or hold by construction, so
   that presenting them as findings would be naive.
3. **What is still open.** Questions that, as far as you can find, earlier
   work did not or could not answer, and that a store of this kind, with
   agents as its writers, could. Be strict: a question counts only if you
   can say what would be measured, against what control, and what answer
   would surprise.
4. **What research could come of it, if any.** Kinds to weigh: none, an
   engineering spike whose worth is inside the project; an experience report
   or essay with a working system; a measurement over many repositories; a
   controlled comparison; a benchmark. For each kind that you hold possible:
   the claim, the smallest study that would support it, what it costs in
   weeks and in runs, the threats to its validity, and where such work is
   published. "None" is an answer, where it is the honest one.
5. **The procedure's weakest points,** as a reviewer who wants to reject it
   would put them, and for each the cheapest change that would meet it.

## What to leave

`src/proposal/code-in-softland-2026-12-05/runs/related-work/VIEW.md`, at
most 400 lines of plain prose and tables, in the order 1 to 5, and at the
end what you could not check. Under 1, one table: the system or work, its
years, what it keeps code as, its rule of identity, how it holds history and
two writers, what was reported, the source, read tonight or recalled.

Have it written by **22:30 UTC** (`date -u` gives the time); a shorter view
on time is worth more than a longer one late. Your last message to the
orchestrator: the path, and your answer to 4 in at most fifteen lines.

# Softland code in Softland: the notebook

What was done, in order, with the time in UTC (Sid's clock is five and a
half hours ahead). An entry says what was run, what was read, and what is a
session's judgment. Changes to [PROTOCOL.md](PROTOCOL.md) after the first act
are written here with their reason. Each builder keeps notes of its own
under `runs/`.

## 5 December 2026

**19:11. The ask.** Sid sent a photo of his sheet "Experiment Sheet - 1",
dated 23-11-26, with: "Figure out how will you run this experiment and then
run it", and asked which questions a session needs answered to run by itself
in the cloud while he sleeps. The session took it as a design step in chat,
then the run.

**19:11 to 19:24. Read, before any view was fixed.** `CLAUDE.md`,
`src-store/MODEL.md`, `src-store/README.md` (the Decisions of 6 to
9 October, of 28 November and of 2 December), the vision log's June notes on
the code ingestor and its pages of 21 October,
`src/proposal/first-maker-2026-10-14/` (the README and decisions 1 to 3),
`src-command/README.md`, `src-runtime/README.md`, the command line's and the
runtime's namespace docstrings, `.claude/skills/design-pitfalls/SKILL.md`.
Not read: the record (softland-memory is not in this container), so nothing
that Sid has said since is known here beyond what those pages quote.

**19:16 to 19:23. Run: can the store run here.** The Clojure CLI was
installed from its release (checksum checked by its installer), and the
dependencies of `:store`, `:store-module`, `:runtime` and `:command` were
downloaded.
- `clojure -M:store -m softland.store.act-proof`: 125 PASSED, 0 FAILED, 1 s.
- `clojure -M:store-module -m softland.store.door-proof`: 292 PASSED,
  0 FAILED, 50 s, on Rama's in-process cluster.

**19:24. Found.** No machine of Sid's is attached to the session
(`list_computer_folders` gave none). The live depot of his line of
2 December is out of reach from here.

**19:25. The plan and four questions went to Sid in chat:** where tonight's
acts live, pushing, a ceiling on cost, and the reading of "CRUD" against
"pure code in data". Each with a default. No answer by 19:37.

**19:26 to 19:28. Run: the whole path, by hand.** The runtime was started on
the in-process cluster (`serve --stand-in-google --first-person-email
first@example.com`), it listened after about 32 s. A stand-in person signed
in through the form; the command line asked to be signed in as an agent
(`sign-in --agent experimenter`) and her yes was posted to the page. Then
`lane new`, `run new`, `give :run.<id> <lane> act`, `write` as the run,
`read` as the run and `acts`: every act was accepted, and the read gave the
value back with its lane, stamp and fact id. That runtime was stopped at
19:33; its store is gone.

**19:29. Run: the census, by a script that is not the program**
(`census.py`, in the session's scratch; the program makes the numbers again
in pass A). Whole file as one value, counted as the store counts a value's
text:

| | files | MB | text | fit in one value | of files | of bytes |
|---|---|---|---|---|---|---|
| all | 3,868 | 230.25 | 3,538 | 3,283 | 84.9% | 17.9% |
| not text | 327 | 113.63 | 0 | 0 | | |
| markdown | 1,916 | 45.72 | 1,913 | 1,795 | 93.7% | 54.2% |
| Clojure | 590 | 12.38 | 590 | 556 | 94.2% | 66.7% |
| EDN | 224 | 1.25 | 224 | 221 | 98.7% | 51.4% |
| other text | 811 | 57.27 | 811 | 711 | 87.7% | 13.2% |

330 files are not text: 291 images, 13 links, 7 PDFs, and others. The 34
Clojure files over the limit are led by the store's own proofs
(`test-store/softland/store/module_proof.clj`, 407 KB).

**19:33. Run.** `git fetch --shallow-since=2026-10-05 origin main`: 450
commits. 120 of them touch `src-store` or `test-store`, 97 on the
first-parent line, from `c70bc34` (6 October) on. `085bca4a` and `c296a459`
are among them.

**19:34. The procedure was written,** with the session's seven guesses,
before any act of the experiment. The acts of 19:26 were the check that the
path works, on a store that is gone.

**19:37. Two builders started,** each from its brief in `briefs/`.
Sid had not answered, so the defaults that he was shown hold: a store that
is thrown away, nothing pushed, two builders at most, the session's reading
of his two words.

A choice of the session's, said here because the plan in chat said "every
act and answer" is kept as files: the acts are kept whole for one tree at
one cut, and for every other act its answer and the SHA-256 of its facts.
The reason: the acts of the wide scopes hold the text of the repository
again, about 116 MB, and they can be made again from the program and the
commit.

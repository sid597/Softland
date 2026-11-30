# Starter: what is left on the sheet of open questions, 30 November 2026

A starter for one session, on Opus at its usual effort. A session wrote it on
30 November 2026 after it rebuilt `src/proposal/OPEN-FOR-SID.md` (commit
`9525393b`). Read it from top to bottom before you open anything else. When
its work is committed it has no further use; where it goes then is Sid's to
say. Paths are from the repository root.

## Where things stand

- On 29 November the sheet gave each of its 21 entries as "Today" and
  "Options". That form is the file at commit `a0b039af`.
- On 30 November, on Sid's word, each entry was rebuilt from its source in the
  repository: the finding as written, quoted with path and lines, and no
  options. That is commit `9525393b`. Its header says what an entry holds.
- `9525393b` holds neither Sid's replies of 29 November nor what the store's
  Decisions already say about an entry. A later test of Group B needs the
  sheet without them, and that commit is the copy the test uses. Part 1 below
  adds both.

## Rules of this run

- The shell is zsh: quote every glob and pattern.
- Never read `src/app/server/env.clj` or a `.env` file.
- Commit on `main`, by concern. Before each commit run `git log --oneline -3`
  and `git status --short`, and stage your own paths by name: other sessions
  work in this checkout. No attribution line in a commit. Do not push.
- Run no proof and no cluster for Parts 1 and 2. They change pages and one
  script.
- Decide nothing about any entry: no fix, no option, no view on whose call it
  is. You add quotes.

## Part 1. Sid's replies, and what the store's Decisions already say

Needs no further word: Sid agreed to it on 30 November ("Group A items carry
your replies of the 29th").

### 1a. His replies of 29 November, under Group A

His replies are one line of the record, ‹584f4bf4› (29 November 2026,
06:20 UTC; the record marks it a long prompt). Print it:

```sh
/mnt/data/projects/softland-memory/bin/memtool line 584f4bf4
```

Between ⟦ and ⟧ it holds `a1:` to `a8:`, each running to the next, and then a
closing note that starts "note there are a few comments and themes emerging".
Copy from that output. Do not retype, correct or shorten his words.

- Under each entry A1 to A8, as its last sub-bullet, add:

  ```markdown
    - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`):
      > <his reply to that number, word for word, all of its lines>
  ```

- `a2` answers what was A2a and A2b; it goes under A2. It runs over two
  paragraphs, the second starting "which brings me to the meta question": both
  go in. `a3` also runs over two paragraphs.
- `a1` is "yes" and `a7` is "a". They answer the consolidation he was shown,
  which is not in the repository. Add to the line above those two quotes:
  "What his word answers is not in the repository."
- The closing note goes once, directly under the heading of Group A, as:

  ```markdown
  > *Sid, 29 November 2026, after his replies* (‹584f4bf4›): <the closing note, word for word>
  ```

### 1b. What the store's page already says

The rebuilding pass found sections of `src-store/README.md` ("Decisions of …")
that speak to these entries. Open each range, and where it does speak to the
entry, add this as a sub-bullet of the entry (or of its sub-part), before
Sid's reply where there is one:

```markdown
  - *What the store's page already says* (`src-store/README.md:first-last`):
    > <the sentence or sentences, word for word>
```

| Entry | Ranges of `src-store/README.md` |
|---|---|
| A2 | 1249-1251 |
| A3 | 1252-1255; 1355-1361 |
| A4 | 1355-1361 |
| A5 | 991-1003 |
| B4 | 1332-1334 |
| B5a | 1269-1271; 1282-1285 |
| B6 | 1182-1190; 1339-1343; 1362-1365 |
| B7a | 1475-1499 |
| B7b | 1426-1440 |

Quote only what speaks to the entry, and give the exact lines of what you
quote. Add no sentence of your own on whether it settles the entry. If a range
does not speak to the entry when you read it, leave it out and say so in your
report.

### 1c. Check, then commit

- Each quote from the README: check it against its lines.
- `python3 scripts/fire` still prints 21 items, A1 to C6.
- `git diff 9525393b -- src/proposal/OPEN-FOR-SID.md` holds added lines only.
- One commit, the sheet alone.

## Part 2. Only on Sid's yes, said in the session that starts you

He was shown these on 30 November and had not answered when this was written.
Do not build them on the strength of this page.

### 2a. Two sentences on the build page, `.claude/output-styles/build.md`

- In "The base of a build", after the sentence that ends "and do not build
  around it." (it starts at line 33):

  > When a mend meets a wall, go back to the finding it was mending and
  > re-derive from there (`CLAUDE.md`, "Systemic repair and caching"). What
  > reaches him is the finding, what was tried and where it stopped, with your
  > position, and not a choice among patches.

- In "What you claim and report", before the sentence "A session does not
  judge or defend its own build" (line 54):

  > For each choice the build makes for someone who uses Softland, say what it
  > chooses and where it lives: a fact someone can set, or code only we can
  > change.

The case behind both, for the commit message: on 28 November two mends of
finding 1 of the review of the program sign-in met walls, and the matter then
reached Sid as three rules to choose among
(`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-program-sign-in.md:29-60`).

### 2b. `scripts/fire` names an entry that carries options

Under its `OPEN` line, `scripts/fire` prints one more line when an entry of
the sheet holds the word `Options` or a `(1)` followed later by a `(2)`: the
ids of those entries. An entry runs from its first line (`- **A1 · …`) to the
next entry's first line or the next heading. The header is not an entry. With
the sheet as it is the line does not print. Check both ways: on the sheet
today, and on `git show a0b039af:src/proposal/OPEN-FOR-SID.md`, where most
entries carry options.

## Part 3. A1, only on Sid's yes

A1 says that four quotes in "Decisions of 26 to 28 November"
(`src-store/README.md:1208-1365`) are not his exact lines. His reply of
29 November to it is "yes", and what that yes answers is not in the
repository. No source for A1 was found in the repository.

A lead from the rebuilding pass, not checked against the record: the README
cites ‹d0f62e81› for "2. yeah this makes sense to me" (line 1268), "5. yeah"
(1233, 1289), "6. yes this was mistake…" and "7. yes" (1318-1319), while
`src/proposal/permissions-2026-11-27/PERMISSIONS.md`, section 6, gives item 5
under ‹e14a5bd4› (line 392) and items 6 and 7 under ‹5e1eac98› with other
words (398, 418).

If he says to do it: open each cited id with `memtool line <id>`, find who
typed a run of words with `memtool who "<run>"`, and put his exact words and
the right id in place of each quote that is wrong. A "Decisions of …" section
changes only on his word, and each change is named in your report with the
old text, the new text and the id.

## What is not in this starter

- Sid's line on the yes page, the command line and the wire: his to give.
- The test on Group B: paid runs, on his word.
- A read of the rebuilt sheet that tries to break it. That is a fresh
  session's, not the session that changes the sheet.

## What you hand back

What you changed, by commit; each README range you left out and why; the
output of `python3 scripts/fire`; and anything in his replies that you could
not place under an entry.

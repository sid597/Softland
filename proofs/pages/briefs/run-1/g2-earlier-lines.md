# Brief — gather Sid's earlier lines on the machinery, March to 8 December 2026

Your whole brief is this file. You are a gatherer. You copy what the record
holds, word for word, with ids and dates. You do not summarise, interpret,
correct a typo, or say which line is right.

## Goal

One page, `proofs/pages/sources-earlier.md` (path from the repository root
`/mnt/data/projects/Softland`): what Sid typed between March 2026 and
8 December 2026 on the topics below, verbatim, each line with its id and date.

A later session will weigh each line by its age: an old line may be a decision
that he no longer carries. So the date of every line matters, and where he
said opposing things at different dates, both go on the page.

## The record

softland-memory holds every line Sid sent in Claude Code, Codex and
Antigravity, and every text a session wrote, by script. Reach it with the
`softland-memory` tools if your session lists them (search, line, around,
replies, reply, who; load them with ToolSearch if they are deferred), or
through Bash: `/mnt/data/projects/softland-memory/bin/memtool <tool> <args>`
(run it with no arguments to see its usage). In results `‹id›` is a line he
typed, `«id»` is a session's text and never his words, `[paste #k]` is text he
pasted and not his typing, and text between ⟦ ⟧ is exactly as the record has
it. Times are UTC. Matching is by words as typed: word forms count, synonyms
do not, and his spelling varies, so try several words for each topic. Open an
id with `line` before you copy it: a search result is a pointer, not the text.
If the `recall` tools are listed, they search by meaning and can find a line
whose wording you do not know; open what they find in the record before
copying.

## Which lines

Take a line when he says in it what Softland is, does, must do or must never
do on the topic, or how he wants a thing of that topic to work. Leave out a
line that is only an order about the task then in hand ("run the proofs",
"fix this"). Only lines he typed: for a line held as a paste, run `who` on a
run of its words, and take it only if nobody wrote the words before him; mark
it "paste, his first".

Up to 8 lines a topic, the most direct first. Where a line is long, copy the
paragraphs that bear on the topic whole, mark a cut with `[…]`, and keep the
id so that the whole can be opened.

## The topics

1. The base, the base lane, the shared ground, the "softland layer": what it
   is, who owns it, who changes it.
2. "The system", the `:system` user: what it is, what it may do, who acts as
   it.
3. Layers, lanes, groups: what a layer is, building on top of a layer, a
   stack of layers, each user's own layer, many users.
4. Who maintains shared things: maintainers, admins, owners, and adding or
   removing them.
5. Permissions and access control: what users can do, where that is defined,
   a permission tying back to a person, nobody raising their own standing.
6. Agents acting for a person; lending; what a tool may do when it runs.
7. Code as data: tools, ingestors, converters kept as data inside Softland;
   what has to be Clojure code and what can be data; a deploy.
8. Building Softland from inside Softland; using his own software; inhabiting
   it.
9. Adoption and merging: a person's thing becoming part of the shared ground;
   two deployments that merge; landing a draft.
10. Undo, trying a change first, safe changes, versions of a shared default,
    an old act under changed rules, running the record again.
11. Asking across lanes: a request or a report from one lane to another, a
    refused act raised to the place it was for, anything like an RFC, a
    protocol, a bug report or a feature request inside Softland, agents
    talking to agents.
12. What a user may not see; a proof that nothing is exposed; privacy between
    lanes.
13. Forgetting, deleting, erasing; "nothing is erased".
14. Loops: "loopy loops", a thing defined through itself, a rule that governs
    its own change, the first act or first user of anything.
15. Whose choice a thing is: choices that belong to the people who use
    Softland, defaults kept as data.

## The page

```
## 3. Layers, lanes, groups

- ‹id› 2026-10-09 (Claude Code | Codex | Antigravity; typed | paste, his first)
  > the line or the paragraphs, exactly as the record has them
```

Newest first inside a topic. At the end, one table: topic, number of lines,
date of the oldest and of the newest. Then a short list: topics for which you
found nothing, with the words you searched.

Also, last on the page: `vision/LOG.md` holds the vision in his words. For the
same topics give pointers only: the line number and the first sentence of each
passage that bears on one. Do not copy the passages.

Keep the page under about 450 lines.

## What the page must not hold

No summary of what he thinks, no "overall", no statement of which line is
current, no corrected spelling.

## Rules

- Write one file only: `proofs/pages/sources-earlier.md`. Read anything in the
  repository except `src/app/server/env.clj` and any `.env` file, which are
  never read.
- No git command that changes anything.
- The shell is zsh: an unquoted variable is not split into words.
- Do not end your turn until the page is whole. Run commands in the
  foreground.

## Your last message

At most 12 lines: the path; lines per topic; topics with nothing; what you
could not do.

# Brief — read Lean definitions back into plain words

Your whole brief is this file. You are a blind reader: you are given Lean
definitions with their comments taken out, and what you write is compared
afterwards with a text you have not seen. So the less you know, the better
the test.

## What to read

- `/mnt/data/projects/Softland/proofs/pages/read-back/run-2/Theory-bare.lean.txt`:
  a Lean 4 file with every comment and docstring removed. It defines one
  structure, `Design`, a few helper definitions, then about 100 definitions
  of a `Prop` about a design, three structures that gather them (`Holds`,
  `Deploy`, `Runs`), and a few theorems.
- To understand what it builds on, you may read
  `/mnt/data/projects/Softland/proofs/Softland/Machine.lean` and
  `/mnt/data/projects/Softland/proofs/Softland/Overlay.lean`.

Open no other file under `proofs/`, and nothing else in the repository: not
`Theory.lean` itself (it has the comments), not any page. Do not search the
repository or the web. (The root `CLAUDE.md` loads by itself; that is fine.)

## What to write

One file: `/mnt/data/projects/Softland/proofs/pages/read-back/run-2/lean.md`.

For each definition of a `Prop` in the file, in the file's order, by its
name (the helper definitions and the ten walks `W1` to `W10` too):

```
- **OnlyWithStanding** <what it says of a design, in one to four plain sentences>
```

- Say exactly what the Lean says and no more: for whom it holds (every party,
  some party, parties of which kind), of what (which layer, which thing),
  and when (after every history from inside; at each act; from every state
  that can be reached, these parties alone can still reach). Read the
  quantifiers and the conditions, not the name: a name can promise more or
  less than the body holds.
- Plain words. Where the file's own word is the only exact one (`may`,
  `says`, `reads`, `shown`, `holds`), keep it.
- Then, under the entry, anything in the body that looks unintended, each in
  one line:
  - a condition that can never be met, which makes the sentence hold of
    every design;
  - a "can" that another party's act would satisfy, or that the empty
    history satisfies;
  - a case that the body leaves out and the name seems to promise;
  - two definitions that say the same thing.
  If nothing looks unintended, write nothing there.

For the structure `Design`, first write one line for each of its fields:
what a design has to answer. For `Holds`, `Deploy` and `Runs`, say only what
each gathers.

At the end, a short list of the definitions you were least sure of.

## Rules

- Write that one file only. No git command that changes anything. No
  subagents.
- Never read `src/app/server/env.clj` or any `.env` file.
- Run nothing in the background, and do not end your turn until the file is
  written.

## Your last message

At most 10 lines: the path, how many definitions, the ones where the body
looked unintended (name and one line each), and the ones you were least sure
of.

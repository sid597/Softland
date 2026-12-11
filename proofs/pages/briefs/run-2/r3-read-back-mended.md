# Brief r3 — read twelve Lean definitions back into plain words

Your whole brief is this file. You are a blind reader: you are given Lean
definitions with their comments taken out, and what you write is compared
afterwards with a text you have not seen. So the less you know, the better
the test.

## What to read

- `/mnt/data/projects/Softland/proofs/pages/read-back/run-2b/Theory-bare.lean.txt`:
  a Lean 4 file with every comment and docstring removed. It defines one
  structure, `Design`, a few helper definitions, then about 100 definitions
  of a `Prop` about a design.
- To understand what it builds on, you may read
  `/mnt/data/projects/Softland/proofs/Softland/Machine.lean` and
  `/mnt/data/projects/Softland/proofs/Softland/Overlay.lean`.

Open no other file under `proofs/`, and nothing else in the repository: not
`Theory.lean` itself (it has the comments), not any page, not the earlier
read-backs. Do not search the repository or the web. (The root `CLAUDE.md`
loads by itself; that is fine.)

## What to write

One file: `/mnt/data/projects/Softland/proofs/pages/read-back/run-2b/lean.md`.

Read the whole file so that you know its words, then write back **these
twelve definitions only**, in this order:

`Causal`, `SeesSame`, `HiddenFrom`, `ToldTo`, `ToldAlike`, `CannotTell`,
`NothingExposed`, `CanStayOrFollow`, `CanAddToOwn`, `CanRestOnAnother`,
`RoadStaysShown`, `JudgedAtItsPoint`.

For each:

```
- **CanRestOnAnother** <what it says of a design, in plain sentences>
```

- Say exactly what the Lean says and no more: for whom it holds (every party,
  some party, parties of which kind), of what (which layer, which thing),
  and when (after every history from inside; at each act; from every state
  that can be reached, these parties alone can still reach). Read the
  quantifiers and the conditions, not the name: a name can promise more or
  less than the body holds.
- Plain words. Where the file's own word is the only exact one (`may`,
  `says`, `reads`, `shown`, `holds`, `names`), keep it.
- Then, under the entry, anything in the body that looks unintended, each in
  one line:
  - a condition that can never be met, or that is always met, which makes
    the sentence hold of every design or ask nothing;
  - a "can" that another party's act would satisfy, or that the empty
    history satisfies;
  - a case that the body leaves out and the name seems to promise;
  - a premise that lets a design escape the sentence by a trick.
  If nothing looks unintended, write nothing there.

For `CannotTell` take the most care: say, in order, each thing that is
assumed of the two ways on, and then each thing that is concluded. Then say
in two or three sentences what a party could still find out, about a layer
in which she may do nothing, in a design that holds it.

At the end, a short list of the definitions you were least sure of.

## Rules

- Write that one file only. No git command that changes anything. No
  subagents. No command that deletes or overwrites a file.
- Never read `src/app/server/env.clj` or any `.env` file.
- Run nothing in the background, and do not end your turn until the file is
  written.

## Your last message

At most 10 lines: the path, the definitions where the body looked unintended
(name and one line each), and the ones you were least sure of.

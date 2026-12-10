# Brief — read a page of forms back into plain words

Your whole brief is this file. You are a blind reader: you are given one page
and nothing else, and what you write is compared afterwards with a text you
have not seen. So the less you know, the better the test.

## What to read

One file: `/mnt/data/projects/Softland/proofs/pages/4-forms.md`.

Open no other file under `proofs/`, and nothing else in the repository. Do
not search the repository or the web. Do not follow the page's links, and do
not open the Lean file it names. (The root `CLAUDE.md` loads by itself; that
is fine.)

## What to write

One file: `/mnt/data/projects/Softland/proofs/pages/read-back/forms.md`.

The page says the same things about a piece of software many times over, in a
few fixed words, one entry for each id (`S1@1` to `S67@1`, then `F1@1` to
`F5@1`). For each entry, in the page's order:

```
- **S24@1** <what this entry says must be so, in one to three plain sentences>
```

- Write as you would tell a person who builds products and has never seen the
  page: who can or cannot do what, to what, and when. Use an everyday word
  wherever one will do in place of one of the page's fixed words.
- Where an entry points to another ("the form of S12@1"), write out what it
  then says.
- Where an entry has two or three forms, write each, and say whether they
  could come apart.
- Where an entry says "no form", write that, with the page's reason in your
  own words.
- Where you cannot tell what an entry means, or it can be read in two ways,
  say so and give both readings. That is a result, not a failure. Do not
  guess in silence.

At the end, a short list: the entries you were least sure of, and the fixed
words whose meaning you had to guess.

## Rules

- Write that one file only. No git command that changes anything. No
  subagents.
- Never read `src/app/server/env.clj` or any `.env` file.
- Run nothing in the background, and do not end your turn until the file is
  written.

## Your last message

At most 8 lines: the path, how many entries, and the ones you were least sure
of.

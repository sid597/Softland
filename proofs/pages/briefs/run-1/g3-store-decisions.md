# Brief — gather the store's decisions that bear on the machinery

Your whole brief is this file. You are a gatherer. You set down what the
store's own documents say, with where each thing is said and whose the
document says it is. You do not say whether a rule is right, and you propose
nothing.

## Goal

One page, `proofs/pages/store-as-built.md` (path from the repository root
`/mnt/data/projects/Softland`), for a reader who has not read the store: the
rules and decisions of the store as built that bear on the topics below.

In the work this page serves, a rule of the store is a candidate "on trial":
it will be held against statements of the product and may be found wanting. So
for each rule the page must let the reader tell a decision that Sid made in
his own words from a default that a session chose.

## What to read

- `src-store/README.md`: every "Decisions of …" section, all dates. It is
  long; read all of it.
- `src-store/MODEL.md`.
- `src-store/CLAUDE.md`, where it bears.
- `proofs/pages/gate-standing-rules.md`: the gate's rules as already gathered
  from the code, with file and line. Do not copy it. Where a decision's
  working is set out there, point to its section.

Read the code only to settle what a document leaves unclear, and say so where
you did.

## The topics

1. Who can send an act: people, agents, "everyone", the system; how the store
   knows who a sender is.
2. The names that the code itself knows (`:system`, `:base` and any other):
   each one, and what the code does with it.
3. Lanes and groups: what each is, how one comes to exist, the base lane, a
   person's lane, a lane's default group.
4. Permissions: the values and what each allows; giving, changing in place
   and ending one; who may end one; the rule that keeps an owner.
5. Lending: an agent acting for a person, the cap on what is lent, what
   happens to it when the lender's own permission ends; a yes for one act.
6. Owners and maintainers of a lane; who owns the base and who can change
   what is in it.
7. The first start: what the store writes by itself (the making act, the
   limits act, anything else), and under whose name.
8. Settings, defaults and limits: what is a fact that can be changed from
   inside, what is fixed in the code, who may change each.
9. Reading: who may read what; the read through a stack of lanes (a lane that
   builds on another, the nearer covering the farther); what a reader is
   never shown.
10. What the record keeps: of a passed act, of a refused act; whether an act
    names the version of the rules or defaults that judged it; running the
    record again; an old act under changed rules.
11. Undo, retiring, ending: what "undo" is in the store; forgetting or
    erasing, if anything is said.
12. Code and data: what the decisions say must be Clojure code and what is
    kept as data; tools, ingestors, sign-in ways.
13. Order: between acts in one lane, between lanes; an act that names
    another act; ids, and what an id is allowed to mean.
14. What the documents say is open, missing or put off on any of these.

## The page

First a glossary: each word of the store that the page uses (lane, group,
permission, lend, and so on), one line each, in plain words.

Then, by topic, one entry a rule:

```
- **Rule.** One plain sentence, in the document's own words where they are
  short.
  Where: `src-store/README.md`, Decisions of 13 October, entry 6 (or file and
  line; or gate-standing-rules.md, its section).
  Whose: Sid's, quoted: "…"  |  given as Sid's decision, no quote  |
         a session's default  |  a call he handed to a session  |  not said.
  Standing in the document: decided | open | replaced by <where>.
```

Under "Whose", copy a quotation of Sid exactly as the document has it, with
the record id if the document gives one. Do not check it against the record;
another gatherer does that.

Keep the page under about 300 lines. Where two decisions of different dates
disagree, give both and say which the document treats as current.

## What the page must not hold

No judgment of a rule, no proposal, no "should". No reading of what Sid meant.

## Rules

- Write one file only: `proofs/pages/store-as-built.md`. Read anything in the
  repository except `src/app/server/env.clj` and any `.env` file, which are
  never read. Never open a file under a `runs/` folder whose name begins
  `raw-`.
- No git command that changes anything.
- The shell is zsh: an unquoted variable is not split into words.
- Do not end your turn until the page is whole. Run commands in the
  foreground.

## Your last message

At most 12 lines: the path; entries per topic; how many are given as Sid's
with a quote, as his without one, as a session's; topics on which the
documents say nothing; what you could not do.

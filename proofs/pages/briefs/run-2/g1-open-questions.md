# Brief — gather what Sid has said on the questions that run 2 has to go round

Your whole brief is this file. You are a gatherer. You copy what the record
and the gathered pages hold, word for word, with ids and dates. You do not
summarise, interpret, correct a typo, say which line is right, or say what
the answer to a question is.

Paths are from the repository root, `/mnt/data/projects/Softland`.

## Goal

One page, `proofs/pages/sources-open-questions.md`: for each of the twenty
questions below, the lines that Sid typed which bear on it, verbatim, newest
first, each with its record id and its date. At most 5 lines a question, the
most direct first. Where he said opposing things at different dates, both go
on the page. Where you find nothing, write "nothing found" and the words you
searched with.

A later session designs a part of the product and has to choose a default
for each of these, or put the question to Sid. It needs to know whether he
has already said something, and when.

## Where to look, in this order

1. `proofs/pages/sources.md` (his words of 9 and 10 December 2026) and
   `proofs/pages/sources-earlier.md` (his earlier lines by topic). Both were
   copied from the record by gatherers on 10 December. A line that is there
   can be copied from there, with its id.
2. The record, for what those pages do not hold. softland-memory holds every
   line Sid sent, and every text a session wrote. Reach it with the
   `softland-memory` tools if your session lists them (search, line, around,
   who; load them with ToolSearch if they are deferred), or through Bash:
   `/mnt/data/projects/softland-memory/bin/memtool <tool> <args>` (run it
   with no arguments to see its usage). In results `‹id›` is a line he typed,
   `«id»` is a session's text and never his words, `[paste #k]` is text he
   pasted and not his typing, and text between ⟦ ⟧ is exactly as the record
   has it. Times are UTC. Matching is by words as typed: word forms count,
   synonyms do not, and his spelling varies, so try several words for each
   question. Open an id with `line` before you copy it: a search result is a
   pointer, not the text.
3. Only lines he typed. For a line held as a paste, run `who` on a run of its
   words, and take it only if nobody wrote the words before him; mark it
   "paste, his first". Never copy a session's text as his.

Where a line is long, copy the sentences that bear on the question whole,
mark a cut with `[…]`, and keep the id so that the whole can be opened.

## The questions

Each has a number that other pages use (an X id). Words in brackets are
search words to start from, not a limit.

1. **X20.** Who holds the base (the shared ground, the base lane) at the
   very first start, and who answers for it when no person is there. [first
   user, root, owner of base, bootstrap, first deployment, admin]
2. **X25, X35.** A new user: does anyone who signs in get in, or does it
   take someone's yes. Are all users equal, or is the first person special.
   [sign in, sign up, invite, allow list, new user, first user, equal]
3. **X26.** One user building on another user's layer or lane: does it need
   the other's yes, and can she put a request to that user's layer. [build
   on top, fork, another user's lane, depend, subscribe]
4. **X27.** A request between layers: must it get a reply or only can it;
   who may read a request and its replies; can it be withdrawn. [request,
   ask, reply, rfc, issue, feature request, inbox]
5. **X28.** Whoever deploys the code: is that a party on the record, with a
   name on each deploy. [deploy, deployment, release, who deployed, version
   of code]
6. **X73.** After a permission ends, may she still read what she could read
   then. Before it began, may she read what was written before she was let
   in. Reads as of an earlier time. [time travel, revoke, after revoke,
   history, as of, past, removed from group]
7. **X32, and A6.** What the software itself decides by (a sign-in way, a
   limit, a default): can it be changed from inside, by whom, what guards a
   change that could lock everyone out, and which things must reach everyone
   with nobody staying behind. [auth provider, sign-in method, limits,
   quota, default, lock out, everyone gets]
8. **X80.** A visitor who is not signed in: what does she see, does she
   stand on the shared ground. [anonymous, visitor, public, not logged in,
   everyone]
9. **X76.** A group: can a group hold a permission, own a lane, or be asked.
   What a group is. [group, team, org, (lane, group), members]
10. **X64.** How many owners or maintainers it takes to remove one, or to do
    something that cannot be undone. [majority, quorum, two people, approval,
    remove owner, vote, consensus]
11. **X50.** When an owner is removed, what happens to what she gave to
    others. [revoke, cascade, back door, re checked, what she gave]
12. **X52.** Going back to the shared default after having her own version of
    a thing. [reset to default, revert, override, shadow, use the system
    one]
13. **X29.** Adoption: a person's thing becomes part of the shared ground, as
    a copy, by handing it over, or by naming it where it stays; who
    maintains it after. [promote, upstream, adopt, merge into base,
    contribute]
14. **X24.** What a part of the shared ground is, and giving someone rights
    over a part only. [granularity, part, scope, per tool, per key, subset]
15. **X45.** Does an agent see what any signed-in person or visitor sees,
    before its person lends it anything. [agent can read, agent default,
    public to agents]
16. **X31, X6.** An agent whose person has left or lost her permission:
    can it still hold or answer for a layer. [agent without owner, orphan,
    on behalf of, agent keeps running]
17. **X51.** Is it enough that what a lane holds is hidden, or must it also
    be hidden that the lane exists. [exists, leak, id, metadata, know that]
18. **X21.** When something asked for can be built inside: who builds it,
    the one who asked in her own layer, or the shared ground's maintainers
    for everyone. [build it myself, who builds, reuse]
19. **X33.** Who may read who changed the shared ground, a request, a
    refused act. [audit, auditable, log, trail, who can see the history]
20. **X10.** Forgetting: something that must be made unreadable for good.
    [forget, erase, gdpr, delete for good, purge, sensitive]

## The page

```
# Sid's lines on the questions that run 2 has to go round

Gathered on 11 December 2026 by a gatherer, from sources.md,
sources-earlier.md and the record. Verbatim. No line here is a statement
until he says so.

## 1. X20 — who holds the base at the first start
- ‹id›, 13 Oct 2026: "…"
- …
(searched with: …)
```

At the end, one table: question, how many lines, the date of the newest.

## Rules

- Write only `proofs/pages/sources-open-questions.md`.
- Never read `src/app/server/env.clj` or any `.env` file.
- No git command that changes anything. No subagents.
- The shell is zsh. Run commands in the foreground.
- Keep it cheap: this is a lookup, not a study. Stop at 5 lines a question.

## Your last message

At most 12 lines: the path; for which questions you found lines and for
which none; anything about the record that the next session should know.

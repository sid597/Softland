---
name: design-pitfalls
description: Use as an adversarial review of a concrete design, plan, stored shape or page of decisions BEFORE it is fixed or put to Sid. Looks for one id, key, word or record doing two jobs; for things fixed at write that could be drawn at read; for sizes built as kinds where a value would do; and for a fix that grew into new building. Also before settling a pick of your own or putting a question or pick to Sid; the last section says how. Complements rama-pitfalls (Rama's own foot-guns). Not for inventing a design, and not for code style.
allowed-tools: Read, Grep, Glob, Bash
---

# design-pitfalls

Run this as an adversarial review of something concrete: a plan, a stored
shape, a diff, a page of decisions. Its job is to break the thing, not to
design it. The rule it checks is in `CLAUDE.md` ("Defaults, not
conflations"). This page is how to hold a concrete thing against that rule.

A session wrote this on Sid's word of 26 November 2026. The questions are a
session's, each drawn from a case that happened in this repository. They are
cases to check against, not laws, and each is his to turn. A question is
added when a real mistake teaches one, with its case. The inventory's first
line, question 7's sentence on what the options share, question 11 and the
last section were added on 30 November 2026 on his word, and the third place
to sort a choice to (those who use Softland) on 1 December 2026; their
wording is sessions'.

## When to run

- Before a stored shape, an id, a key or a word of the product is fixed.
- Before a plan becomes the base of a build.
- When one of the signs on the root page shows.

## First, the inventory

Before any question, list from the thing under review:

```text
what is being asked, without the code: who is trying to do what and what
goes wrong, on one case
  -> its kind (a defect, a default that can be turned, a policy someone
     could set, a form kept for good: in an act, or shown to someone; a
     table the gates rebuild is not), what forces an answer now, and whose
     it is: theirs who use Softland, Sid's, or yours (`CLAUDE.md`, "Who
     decides what")
each id, key, word and record
  -> every job it does: what reads it, and to decide what
  -> for each job: decided when (at write, at read), can it change later,
     one or many, who changes it
what the change fixes for good
  -> stored in an act, or shown to someone
```

A job that cannot be said in one plain sentence is a finding by itself.

## The questions

1. **Does one id, key, word or record do more than one job?** Name each job.
   Case: one id of the store is the order of its acts, and by the store's
   pages it also decides who may write, who may see, what a read looks
   through and who sets its settings. A session's reading: only the first has
   to be that id.
2. **Do the jobs on one thing differ in when they are decided, in whether
   they change, or in how many there are?** Then they are two things, and
   "the same for now" is a default value. Case: `:see-and-act` is one word of
   a permission for two rights. Who may see is asked at each read; who may
   act is decided once by a gate, and its answer is kept.
3. **Is a size, a kind or a limit built as a form where a value would do?**
   Case: a permission covers a lane, one run or one exact act, each as a form
   of its own, so each further size is another build. Sid: "providing
   spectrums of possibilites and choosing a single defualt to start with"
   (‹45c7127b›, a long prompt).
4. **What does this fix for good, and does it have to be fixed now?** His
   test for what an act's order has to hold: "what does an act need to decide
   while it passes at "one present moment" through the system" (‹68b2b592›).
   What that moment does not need can be drawn later from acts that are kept
   whole: "why do we need to answer and discuss this at this stage? we have
   the stamps for each act right?" (‹23f4a742›).
5. **Is something decided at write that could be drawn at read?** Case: what
   an act belonged to was fixed by the unit it was born in: "we cannot
   provide granularity after the fact that it is committed" (‹9e06f4fe›,
   dictated).
6. **Is the finest grain kept?** "we can combine these to make a bigger one
   but can't decompose it to atomic units later on" (‹e36008e1›).
7. **Is a choice of design treated as an either/or?** Say the range it is a
   point of, and the default. Or do the options share something that need
   not hold? Case: whether one holder may have a second permission was
   framed as a yes or no, where how many a holder may have is a range: "why
   is it being presented as a binary decision? we are a provider of
   spectrum" (‹6db69c3b›).
8. **Does a name say more than the thing does?** Say in an example what the
   built thing is, and hold the name against it: is the thing the whole of
   what the name means, a part of it, or something that only matches it
   today? Case: the store's unit of order was named "layer", the word for a
   group of acts of any size (`src-store/README.md`, the Decisions of
   25 November 2026).
9. (Removed on 27 November 2026. The number stays empty so that 10 keeps its
   number.)
10. **Is this the fix, or building on top of the fix?** Case: the plan for
    that rename took in the four pieces that come after it: "this is only
    related to what we already did and fixing that mistake anything we need
    to build on top of it is different" (‹f07c97d1›).
11. **Is something fixed in code that someone inside Softland could set as a
    fact, or keep there as data and change?** Ask it of the rule, and of the
    program that holds the rule. Say which it is: data someone in Softland
    sets or shapes, still code until something you name, or outside the land
    for good; and for the last, what breaks otherwise. While it is still
    code, the code keeps the smallest thing that works, as a default: a
    defect in it is mended, and no new rule is designed there. Case: how the
    command line reads a bare word (text or data) was picked and put in its
    code. Sid: "why is it being done in code and not code as data directly
    in softland?" (‹584f4bf4›, a long prompt).

## The brake

A split has a cost: one more name, one more thing to hold in mind. The root
page's test stands: split only what differs in lifecycle or in count. A
finding says what the two jobs are and how they differ. "These could be
separate" is not a finding.

## How to answer

- Each finding: the thing, its jobs, how they differ, what it costs to
  separate them now, and what it costs later (what will have been stored,
  shown or built on by then).
- Quote the line or the code, and say what you read and what you did not.
- In a review, name no fix beyond the split. The design is its author's and
  Sid's.
- When nothing is found, say which questions were asked, and of what.
- Rama's own traps are `rama-pitfalls`; what is written beside the store's
  code is `src-store/CLAUDE.md`. This page repeats neither.

## When you settle a pick yourself, or put one to Sid

The inventory and the questions come first, as in a review. Then:

- What do all the offered options take as given? Say it in one sentence,
  then say what the choice looks like without it.
- Walk the leading option through one hostile case, step by step: a retry, a
  late push, or a party who is not trusted. Say where it breaks, and whether
  it breaks by refusing or by leaking.
- Give the pick, what it costs, and the case in which the neighbouring pick
  wins. Say whether that case holds today and quote the line or the number
  that shows it, or say that you did not check. When the neighbouring pick
  wins for someone who uses Softland, the choice is theirs (`CLAUDE.md`,
  "Who decides what"): your pick is only the default, and what you bring is
  whether they can turn it today, and what is missing if they cannot.
- "This is the wrong question", "this is not due yet", "this is ours to
  take, not Sid's" and "this is theirs who use Softland to choose" are picks
  too, and carry the same.

# RA2 · A2's changes to the act and its door, broken before the merge

16 December 2026, one session (fable, xhigh), no subagent. Brief:
`RA2-read-act-door-diff.md` beside this page. A session's read of
`git diff 945f0dda..path2/act-door` in the worktree
`/mnt/data/projects/Softland-path2-act-door`. The tip is `c65e9157`, "A2
part 2 done:"; its code is as at `dd521caa`. Nothing on the branch was
changed: every fix here is proposed, not made. Each break says how it was
shown: **[run]**, a run printed it, with the script's name; **[read]**, read
in the code and not run. Every run was on a scratch copy made with
`git archive <commit> src-store test-store deps.edn | tar -x`, but for the
two proofs, which also ran in the worktree as they are. The scripts and what
each printed are at the end.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`. "The report" is
`R5/A2-report.md` on the branch. "The first review" is
`R4/night/act-door-review.md`: its breaks are B1 to B9 and its changes N1 to
N8. Line numbers are of the files at the tip.

## What comes to Sid

### The verdict

**Merge after the named changes.**

What the diff was to build, it built, and no run broke it: the form of
`:based-on`, the deploy's word, an act's own item by its place for the acts
that take T, the stray test, the keys of small order, the keywords that do
not read back, a literal for every id. No break below touches a byte of what
she sends in act 1, or of an id.

Three things are not as the report says. Each was shown by a run.

1. **The door's whole step takes 0.63 to 0.74 s on a thing within every
   ceiling**, not about a tenth of a second (Break 1). One function is the
   cause. Changed on a scratch copy, it gives 0.13 to 0.18 s and moves no
   byte of any text.
2. **The proofs' literals hold one of the two paths by which the text of a
   collection is written.** Of 47 one-line changes to what is kept for good,
   17 pass both proofs (Break 2). The function of point 1 sits on the path
   they do not hold.
3. **The number of their own that the two kinds have is a ceiling on them
   too.** Her 65th ending in a window has no room, even when her other acts
   have room for a thousand (Break 3).

Six changes follow from the breaks, all in brief A's own files and proofs:
one session's work. None changes what brief H calls, so H's first part need
not wait for them. The numbers below are yours to say. I would say them
once change 2 is made: they were chosen on a table that lacks the worst
input.

### The numbers A2 set

Measured on your desktop (Ryzen 9 9900X, 24 threads, JDK 21.0.13.1,
`-Xmx4g`), 16 December, 18:51 to 19:12. The load was 1.2 to 2.1 of 24, and
my own JVM was one of it; it is printed beside each line at the end. Each
figure is the door's whole step, three runs after one to warm. A2's own
table, run again at that load, gave its numbers back to within a tenth.

| The number | What I measured | One thing a person could rightly want to send that it now refuses |
|---|---|---|
| `:parts` 65,536, new. Every collection counts one, and so does every part that is none | The things it binds: a set of 65,436 numbers of 7 digits 28 to 48 ms; of 256 bits 77 to 86 ms; decimals of 256 bits that end in 64 zeros 85 to 118 ms. Over it: turned away in 2 to 22 ms | A table of 256 by 256 numbers as one value: 65,793 parts. A day of one-second readings, 86,400 numbers, as one value. An act of 1,000 rows of 60 fields each. Each passes as one text of up to 1 MiB, or as several acts |
| `:number-bits` 256, from 217,706. That is 77 digits | A set of 65,436 such numbers 77 to 86 ms. A set of 2,044 vectors of 31 of them, alike but for the last, 132 to 154 ms | The number 2^256 itself, which has 257 bits. A hash of 512 bits or a key of 2,048 bits written as a number. 60!, which has 82 digits. π to 100 places as a decimal. Each passes as a text |
| The bytes of one thing, 25,165,824, now counted as the text will cost or more. The number is not changed | One string of that size 62 to 81 ms. A set of 65,436 strings alike 124 to 153 ms (the report: 131 to 165). **A set of 32,718 vectors, each of one string, alike but for the end: 629 to 688 ms**, and 446 to 741 ms with letters outside the first plane (Break 1). After change 2, on a scratch copy: 128 to 169 ms and 130 to 181 ms. Over it: turned away in 29 to 32 ms | A thing whose text is 23.8 MB, which is 1.36 MB under the ceiling, and which holds 65,000 numbers such as `1.5` beside one long text. Each such number counts 24 bytes and writes 3 |
| The pacing: 64 of each of the two kinds in a window | The test of a kind costs 11 µs, whatever the thing's size. A person at a pace of zero can write 128 things, 1 MiB, in a window. **The window's length is nowhere on this branch**: the number says nothing until a caller gives one | Her 65th ending in a window, when her other acts have room (Break 3) |
| The pacing: 8,192 bytes for a thing of either kind | An ending of 176 ids fits; with her signature, 160 ids are 7,777 bytes of the record's text | Ending 200 permissions in one act as a taking away. It is paced as any act; sent as two, it fits |

**Not lowered, as sitting 3 asked** [read, and run: r6, r10]:
`:thing-bytes` 25,165,824, `:act-bytes` 18,874,368, `:value-bytes`
1,048,576 and `:facts` 1,024 are the numbers of `945f0dda`. Two of them
bind less than their number says now: the bytes by the count in the table
above, and 1,024 facts only while they average 57 parts each.

### Questions that are yours

1. **The bytes of one thing: stay at 24 MiB, or go to 16 MiB?** The report
   says 16 MiB would meet the tenth of a second. At the tip it would not:
   the worst thing takes 448 to 510 ms at 16 MiB. After change 2 it takes
   128 to 181 ms at 24 MiB, and 112 to 137 ms at 16 MiB. **Position: stay
   at 24 MiB.** Lowering buys a third and still misses 100 ms, and it puts
   the 18 MiB of one act out of reach. The door's time is spent on the
   sender's own thread. "About a tenth of a second" then holds to the factor
   of two that the store's own page names.
2. **Yes to `:parts` 65,536 and `:number-bits` 256?** **Position: yes to
   both.** A release can raise each and cannot lower it, so the low number
   is the one to start from, and what each refuses has a way through as
   text.
3. **Yes to 64 a window and 8,192 bytes for the two kinds?** **Position:
   yes, with change 3.** They are numbers of a function that nothing calls
   yet, and nothing of them is kept for good. The window is the callers' to
   give.

## The breaks, worst first

### Break 1. The door's whole step takes 0.63 to 0.74 s on a thing within every ceiling **[run: r3b, r8, r9]**

- **The runs.** Each thing below is within every ceiling (`ceilings/over`
  gives nil) and was appended. Three runs after one to warm.

  | A thing within every ceiling, in one row's `:v` | Door, ms | Gate's check, ms |
  |---|---|---|
  | The report's worst, for reference: a set of 65,436 strings of 381 letters, alike but for the last six | 124–153 | 152–264, refused |
  | A set of 32,718 vectors, each of one string of 761 letters, alike but for the last six | **629–688** | 691–788, refused |
  | The same, the strings of 190 letters outside the first plane | **446–741** | 536–734, refused |
  | A map of 21,812 keys, each a vector of one string of 1,141 letters alike | 637–684 | 743–792, refused |
  | The same set of vectors, inside 250 vectors | 645–680 | 752, refused |
  | A set of 380 vectors, each of one keyword of 65,534 letters | 340–351 | 392–395, refused |
  | A set of 2,044 vectors of 31 numbers of 256 bits, alike but for the last | 132–154 | 162–164, refused |
  | **What a gate takes:** 17 rows, each a set of 1,900 vectors of one string of 539 letters; each value under 1 MiB | **338–364** | **377–405, `:ok`** |

  "Refused" is `:value-too-large-for-the-store`: the gate makes the whole
  text of a value of 24 MiB to learn that it is over 1 MiB.
- **Turning away costs the same, where the word comes after the digest.**
  The same set with half of a surrogate pair in its last string:
  `:read-the-act` after 615 to 621 ms. The same set and a function of the
  base point that throws: `:stamp-the-base-point` after 631 to 641 ms. A
  thing over a ceiling is turned away in 22 to 32 ms, and one with a
  `:based-on` of another form in 30 to 32 ms. Only a caller in the server's
  own process can make the surrogate; any thing can meet the second.
- **Why.** A set is written in the order of the texts of its parts, and a
  map in the order of its keys'. Two parts that are strings, numbers or
  keywords are compared by the JDK, as two strings. Two parts that are
  collections are compared by `text/compare-texts` (`text.clj:370`): their
  first 64 characters, and then, when those are alike,
  `compare-by-pieces` (`:353`), which walks both texts from their start one
  character at a time. So the cost is the bytes of the thing, times the
  comparisons of a sort, times a few nanoseconds. The count of parts does
  not bound it: 32,718 vectors of one string are 65,436 parts.
- **Why the proof passes.** The sentence "The door's whole step on the
  heaviest things within every ceiling takes about a tenth of a second"
  (`door_proof.clj:494`) tries four things: two sets of numbers, one
  string, one set of strings. No part of any of them is a collection. Its
  bound is 250 ms. The report's table has sets of vectors, each of zeros:
  their texts are short.
- **Sentence 19 says more than it shows** (`door_proof.clj:465`): "the
  heaviest thing that fits in a frame" is five things, each over a ceiling.
  A thing turned away after the digest is not among them.
- **Law.** Law 49, sixth pass: "The ceilings on one act are set so that the
  door's work on one thing is about a tenth of a second." Sitting 3, "For
  A2, part 2", item 3: "the same for turning away a thing over a ceiling".
- **A gate pays more** [run for the check; read for the digest]. The check
  of the heaviest thing a gate takes is 377 to 405 ms. A gate that takes
  the digest again, as today's does, adds the door's 338 to 364 ms. The
  store's own note sets "about 100 ms of a gate's work" for one act
  (`declaration.clj:62-70`).
- **Lowering the bytes alone does not mend it** [run: r9]. At 16 MiB the
  same two sets take 448 to 464 and 499 to 510 ms.
- **Proposed fix (change 2), tried on a scratch copy** [run: r3b, r9, r7,
  r6 on the copy]. In `compare-by-pieces`, the run that the two pieces share
  is compared by `String.compareTo`, and the walk goes on after it. Nine
  lines. Then:

  | The same things, on the trial copy | Door, ms | Gate's check, ms |
  |---|---|---|
  | The set of 65,436 strings | 126–143 | 263 |
  | The set of 32,718 vectors of one string | 128–169 | 183–273 |
  | The same, letters outside the first plane | 130–181 | 148–265 |
  | The map of 21,812 keys | 126–134 | 258 |
  | What a gate takes: the 17 rows | **91–98** | **145–167, `:ok`** |

  No byte moves: 3,000 collections made to go past the 64th character have
  the same text and the same digest on the tip and on the trial copy (r7),
  the corpus's 17,093 lines are the same (r6), and both proofs pass on the
  copy, 42 and 40. Whoever makes the change measures again, and the
  sentence at `door_proof.clj:494` gains these things. Change 1 comes
  first: the literals do not hold this path (Break 2).

### Break 2. The literals hold one path of the text of two, and no number **[run: mutate.py]**

- **The run.** 47 copies of the tip, each with one small change to what is
  kept for good, and both proofs on each. 30 fail a proof. **17 pass both**,
  42 of 42 and 40 of 40:

  | What was changed | Why it is kept for good |
  |---|---|
  | The text of a collection that sits inside a set, or is a key of a map: a vector's bracket, a set's, a map's; a set left unsorted; a map left unsorted; the space between the parts of a long one (six changes) | A set of vectors, and a map keyed by a vector, are values a gate takes. Their text is under law 54's digest and under her signature |
  | The text of a list, of a class no gate takes (`#other`), of a keyword that does not read back (`#keyword`), of bytes (`#bytes`), of not-a-number (five changes) | The door appends such a thing, a gate refuses it, and the digest of a refused act is kept beside its id for good |
  | `:number-bits` 256 to 257; `:parts` 65,536 to 65,537; `:thing-bytes` one more; a double counted 23, not 24 (four changes) | A ceiling cannot be lowered while an edition that took more is read (law 49) |
  | A row's key renamed in the content, as its entity is (one change) | The content digest is kept in every voice and every exact cover (Break 6) |
  | `free-bytes` 8,192 to 8,193 (one change) | Not kept for good: it is in the list for the numbers you are to say |

- **Why.** The one text is written by two paths. A part that no order needs
  is written as the walk meets it (`feed-part!`, `text.clj:613`). A part
  that a set or a map has to sort by is made first as a tree of pieces
  (`made-of`, `:428`; `next-piece!`, `:315`). The fixed act of the literals
  (`door_proof.clj:141-150`) holds one set, of numbers and strings, and one
  map, keyed by keywords: nothing in it is a collection inside a set or a
  key. So the second path is under no literal. The ceilings' sentences
  build their things from `ceilings/ceilings` itself, so no number is held.
- **"Never fewer" passes for the wrong reason.** With a double counted 23,
  the sentence at `door_proof.clj:521` still passes: its three doubles sit
  in a vector, whose brackets and spaces are counted with two bytes to
  spare.
- **The first review's three lines** [run: mutations 00, 01, 02]. The id's
  first word: both proofs fail. The hash of the digest, and the text of a
  UUID: the door's proof fails and the act's passes, since the act's proof
  holds ids and no digest.
- **What it costs now.** Change 2 edits `compare-by-pieces`, on the path no
  literal holds. A slip there would move the bytes of a set of vectors and
  both proofs would pass.
- **Proposed fix (change 1).** The fixed act's value gains a set of two
  vectors, a set of two sets, a set of two maps and a map keyed by a vector
  and by a map, each with a text longer than 64 characters and alike to the
  64th. A second fixed thing, which no gate takes, holds a list, a symbol,
  a ratio, bytes, not-a-number and a keyword that does not read back, with
  its text and its digest as literals. One sentence holds the eleven
  ceilings, `:value-bytes`, `:act-bytes` and the pacing's two numbers to
  literals.

### Break 3. The number of its own is a ceiling too: her 65th ending has no room **[run: r4]**

- **The run.** A plain act that ends one id, 64 already sent in the window:

  ```
  the 64th and the 65th taking away in a window, her other acts at a pace of zero: true false
  the 65th taking away, when her other acts have room for 1,000 and she has sent 3: false
  the same 65th with one entry of :based-on, so that it is paced as any act: true :other
  the 65th "I am here", when her other acts have room; and with a row beside it: false true
  ```

- **Why.** `pacing/room?` (`pacing.clj:70`) gives a thing of either kind
  room under its own number "and under no other". So the number that was to
  keep her room when her other acts are used up is also the most she may
  send when they are not. At `945f0dda` the 65th had room.
- **It is walked round by saying more.** One entry of `:based-on`, or a row
  beside an "I am here", and the same thing is paced as any act and has
  room. A tool learns to pad.
- **Law.** Law 58: "The door's pacing always leaves each person room for
  acts that only take away and for an 'I am here'."
- **A pace that cannot be read bounds nothing** [run: r4]. The report's
  item 7 says that the pacing gives no room when its counts cannot be read.
  That holds for a count that throws. It does not hold for these:

  ```
  sent holds no count of the kind                room for a taking away: true
  the pace's number for the kind is 64.0         room for a taking away: true
  the pace's number for the kind is 64N          room for a taking away: true
  the pace's number for the kind is a text       room for a taking away: true
  her other acts: a pace of 10.0 for :acts, a million sent: true | a pace of 10N: true | no :acts in the pace: true
  ```

  Each of those had a million sent, of the kind or of her other acts. A pace that came through a reader as
  `64N` opens the flood that B6 was about. For `:acts` this was so at
  `945f0dda` too.
- **"Holds nothing else" has one hole** [run: r4]. A taking away with 8,000
  bytes of anything under `:signature` is of its kind, and the door appends
  it; a gate refuses it. `of-its-kind?` (`pacing.clj:40`) reads the form
  without the signature and does not read the signature's form. The 8,192
  bytes bound it.
- **Proposed fix (change 3).** A thing of either kind has room under its own
  number, or else under `:acts`, where the caller then counts it. A number
  of the pace, or a count, that is there and is no whole number of fixed
  width gives no room. The signature is read to its form.

### Break 4. The gate's check alone now takes a record whose sign-in names another party **[run: b5 at the tip, r6]**

- **The run.** The first review's own script, at the tip:

  ```
  B1 Zed's thing under Asha's :who, lane and pick: door :appended | a stray? :sender-not-who-signed-in | the gate's check: :ok | its act id is the id of Asha's own act: true | one digest? false | Asha's own act, alone: :ok
     Zed sends Asha's act itself, bit for bit, before she does: gate's check :ok | one id and one digest with hers? true
  ```

  At `945f0dda` the check refused both, `:sender-not-who-signed-in`. In the
  corpus, each of the eighteen kinds, sent by Zed under Asha's `:who`: the
  check alone says `:ok` for every one (r6).
- **Why.** N5 moved the test to `stray-reason`, and the report's item 1
  took the rule out of the check, rightly: a refusal there would be
  answered under her id. What is left is a sentence in a docstring: "What
  must hold: the thing is no stray" (`declaration.clj:396`). A gate that
  calls `check` and not `stray-reason`, or the two in the other order,
  takes Zed's act as Asha's.
- **Proposed fix (change 5).** `check` asks `stray-reason` itself and gives
  the stray's word apart, `{:stray word}`, before anything else. A gate then
  has one function to call, and no order to keep.

### Break 5. At the edge of a ceiling the door takes a thing and the gate refuses it for that ceiling **[run: r10]**

- **The run.**

  ```
  a vector of 65511 numbers (the most within the parts is 65511 ): door :appended | the gate's check of the record: :too-many-parts-for-the-store
  a vector of 65496 numbers (the most within the parts is 65511 ): door :appended | the gate's check of the record: :too-many-parts-for-the-store
  a vector of 65495 numbers (the most within the parts is 65511 ): door :appended | the gate's check of the record: :ok
  a string of 25165423 letters (the most within the bytes is 25165573 ): door :appended | the gate's check of the record: :thing-too-large-for-the-store
  ```

- **Why.** The door walks her thing. The gate's check walks the record,
  which holds the door's five stamps too: 16 parts and some 200 bytes more
  (`declaration.clj:385`). For the bytes this was so at `945f0dda`. For the
  parts it is new with N3.
- **What it costs.** Law 49: what the door turns away "is not an act".
  Here the door takes it, and it is kept and refused with the word of a
  ceiling that the door was to hold. It is a band of 16 parts.
- **Proposed fix (change 5).** The check walks the record without the
  door's five stamps, whose own form bounds them.

### Break 6. An own item is renamed by the kind of leaf it sits in, not by what it is **[run: r1; mutation 37]**

- **The run.** One act from Asha with pick 2, Asha with pick 3 and Zed with
  pick 2, an own item in each place where the form holds an id. Six of
  eighteen lines, each cut short here; they are whole at the end:

  ```
  a seat that names the ownership the act starts                 one content? true  | in the content: 0
  a lend :from a permission the act gives                        one content? true  | in the content: 0
  a row whose entity :e is an own item                           one content? true  | in the content: 0
  a row whose key :k is an own item                              one content? false | in the content: #uuid "3c1a9faa-…"
  whose-agent, its :pick the id of an own item                   one content? false | in the content: 0
  a seat that names item 2 of an act of two items                one content? false | in the content: #uuid "8eeac5bc-…"
  ```

- **What holds.** The two cases of B1, the seat and the lend, and a
  narrowing: one content from every sender and pick. Two acts that do
  different things with one content: none found. An item of another act of
  hers, and of her act in another lane, stays an id.
- **What does not.** `content` renames at every leaf `:uuid` and `:id`
  (`act.clj:853`). A row's key is the leaf `:plain-key` (`:613`), so a row
  whose entity is an own item is renamed and one whose key is an own item
  is not: that content fits one sender with one pick, which is B1 again
  for an exact cover of such an act. And the `:pick` of "whose agent"
  (`:687`) is a `:uuid`, so a pick that equals an own item's id is written
  as a place, though a pick is no item.
- **Against the core** [read: `Core.lean:1250-1277` at `af839ec6`].
  `Id.inAct` renames any id whose act is this act, at any index. The store
  renames indexes 0 to the count of `:facts` less one, since an id past the
  last cannot be told from any other hash. So an act that names item 2 of
  its own two items has one content in the core and three in the store. It
  names nothing that exists, and a gate refuses it either way. The core
  renames a start's `src` and `replaces` and a seat's id, and nothing in
  `ends`, in a voice's `under` or in a place. The store renames those too.
  Each difference is on an act that no gate takes.
- **Why the proof passes.** The sentence (`door_proof.clj:242`) holds the
  seat and the lend. With a row's key renamed too, both proofs pass
  (mutation 37): which places are renamed is held by no sentence, and it
  is kept in every voice and every exact cover from the first one on.
- **Proposed fix (change 4).** The form says which parts hold the id of an
  item, and `content` renames those and a row's entity and key alike; a
  pick is not one. The sentence holds each place.
- **A cost for brief H** [run: r1]. `content` makes the id of every entry
  of `:facts` before it reads one: 3.1 ms for an act of 1,024 rows, and
  571 ms for a thing of 200,000 rows that no ceiling has met. A gate asks
  it only of a record that passed `check`.

### Break 7. On JDK 17 or 18 nothing stops the store, and it signs another text **[read]**

- **What the page says.** `src-store/README.md` now requires JDK 21 or
  later, and says why. The door's proof holds fifteen doubles' texts, 2e23
  among them, and `(<= 21 (.feature (Runtime/version)))`.
- **What the code does.** `double-text` (`text.clj:122`) calls
  `Double/toString`. Nothing at load and nothing at a send reads the JVM's
  version. The store's files use `java.util.HexFormat`, which the JDK has
  from 17 on, so a JDK older than 17 cannot load them. JDK 17 and 18 load
  them, and write 2e23 as `1.9999999999999998E23`: another digest, and her
  signature signs it. Only the proof, run on that JVM, would say so.
- **Not run.** This machine has JDK 21 and JDK 24 and none older. On JDK
  24.0.1 both proofs pass, 42 and 40 [run].
- **Proposed fix (change 6).** `text.clj` tests at load that
  `(Double/toString 2.0E23)` is `"2.0E23"`, and throws if not. It tests
  what the JVM does, not its number.

### Smaller

- **`act/parse` alone takes a `:based-on` of any count** [run: r2]. 4,097
  entries: the door says `:based-on`'s ceiling, the gate's check says
  `:too-many-based-on-for-the-store`, and `parse` says `:ok`. The count is
  the ceilings', by design; a caller of `parse` alone does not have it.
- **A `:based-on` of the form still holds 97,280 bytes that nothing reads**
  [run: r2]: 4,096 entries of 128 bits and 62. It is in each taken act, and
  no limit counts it. That is the form you said yes to; it is a size, not a
  break.
- **An Integer, a Short and a Byte are whole numbers of `:based-on`** [run:
  r2]. The record keeps each as sent; its text is a long's.
- **An "I am here" in a part, or from a stranger in the base's policy, is
  of its kind** [run: r4]. The pacing reads no place. The number bounds it.
- **The harness's sentence 2 fails in my scratch copy** for want of a
  repository there, not for a file (see "The harness").

## What held

No break was found in these, each by a run.

- **N2.** 39 shapes of `:based-on` that are not the form: for each the door
  appends nothing, and the gate's check of the same thing refuses it. For
  35 the door says `:take-its-based-on` and the check
  `:based-on-not-ids-to-whole-numbers`; for four a ceiling or the keyword
  test comes first at both. Ten shapes of the form are appended as sent
  (r2). A list of pairs, a keyword for an id, a negative number, 2^62, a
  ratio, a double, a nil, a nested value and 4,097 entries are among the
  39.
- **N1, for the acts that take T.** A seat, a lend and a narrowing that
  name an own item: one content from Asha with pick 2, with pick 3, and
  from Zed (r1; b1, C1).
- **The deploy stamp.** In the place of a sign-in way the form takes a UUID
  or the keyword `:deploy`, and no other word: not `:Deploy`,
  `:deploy/deploy`, `:softland.store/deploy`, a keyword with a space after
  it, the symbol, the text, `:system`, nil (r4).
- **N5, N7, N8, B9.** The first review's own lines at the tip: a stray; the
  key refused, and its signature `:key-malformed` for three digests;
  `:read-the-act` for both keywords; `:row-says-two-states`; `:id-text`
  (b1, b3, b5).
- **The faster paths move no byte.** 7,093 things through both trees: no
  text and no digest differs. 4,000 decimals stripped and 6,000 keywords
  tested: the same answers at `945f0dda` and at the tip (r6). The six
  digests that the first review printed for values the diff did not touch
  are the same hex at the tip (b3).
- **The literals on another JVM.** Both proofs pass on JDK 24.0.1.
- **The harness's sentence for the act door.** 0 differences on 929
  histories (see "The harness").

## The changes, one by one

| | The first review's script, at the tip | An input its sentence does not cover | A wrong reason, or a way round |
|---|---|---|---|
| N1 | b1, C1: `4411903299a0` from Asha with pick 2, with pick 3 and from Zed | A row's key; a pick; an index past the last (Break 6) | Which places are renamed is held for two of them (mutation 37) |
| N2 | b1, P1; b4: `:take-its-based-on` | None found in 49 shapes | `parse` alone has no count |
| N3 | b2, b4: every input of the first review is turned away, in 0.1 to 47 ms | A set of vectors of one string each (Break 1); a thing turned away after the digest | "Never fewer" passes with a double at 23 (Break 2); the band of 16 parts (Break 5) |
| N4 | Its three lines: the id's word fails both proofs; the hash and the text fail the door's | The second path of the text; the numbers (Break 2) | |
| N5 | b5, B1: a stray | None found | `check` alone says `:ok` (Break 4) |
| N6 | b1, P1: no room for the three | The 65th, when her other acts have room (Break 3) | A pace of `64.0`; a signature of 8,000 bytes |
| N7 | b1, S1: `:key-malformed` three times; the form refuses the key | None found | |
| N8 | b3: `:read-the-act` for both | None found; 6,000 keywords agree on both trees | |
| B9 | b1, F1: `:row-says-two-states`; b5, B2: `:id-text` | None found | |
| The stamp | | Only `:deploy` and a UUID are taken | On any record: see "What the branch lets through" |
| `:give` | A note; no check holds it | | |

## What the diff widened

Every input that the tip takes and `945f0dda` refused. Two were found, by
reading the diff and by the corpus (r6: 93 things written by hand, 7,000
made by chance from one seed, each through both trees).

1. **`:deploy` in the place of a sign-in way.** The door stamps it and the
   gate's check takes it. The answers call for it.
2. **A record whose sign-in names another party than its `:who`, in the
   check alone.** It is now a stray. A gate that tests for a stray first
   takes nothing more than before: of the 7,093 things, none is taken at
   the tip that was not taken at `945f0dda` (Break 4 is what happens
   otherwise).

Everything else narrowed. Of 1,472 things taken at `945f0dda`, 619 are
taken at the tip. The other 853: a `:based-on` of another form 690; a
number over 256 bits 158; a keyword over 256 letters in `:based-on` 2; a
row with `:v nil` and the slot 1; over the parts 1; a key of small order 1.
The pacing gives room nowhere that it did not.

### What the branch lets through with `:deploy`

[run: r4] The form takes `{:who <party> :verifier :deploy :at <point>}` on
any record: in any lane, on an owner act outside the base, from an agent,
from `:system`, as of any base point. The door stamps what its caller
gives. The gate's check says `:ok` for each. That `:deploy` is good only in
the base, only from the first owner and only until the policy has ever
held a sign-in way is all the gate's rule (law 23), and no line of this
branch holds any of it.

## What is fixed for good with no answer behind it

The report's own list, held against the diff: it stands. A thing whose
sign-in names another party is a stray; a key is refused by seven y and a
text that names no point is taken; a nil `:v` beside the slot is two
states; a keyword in a setting's or a piece's value is held to 256; an own
item is written as its index from 0; the word `:too-many-parts-for-the-store`;
what a part is; the door's bits lowered before any release.

What it missed, each a session's, yours to stop:

1. **Which places of the content are renamed** (Break 6): every `:uuid`
   and `:id` leaf of the four fields, so a row's entity and not its key,
   and a pick. Kept in each voice and each exact cover.
2. **The gate's word `:based-on-not-ids-to-whole-numbers`.** A refusal's
   word is kept in the record of act ids. The report lists the door's
   `:take-its-based-on`, which no record keeps.
3. **How a byte is counted.** A double 24; a collection 3, and one for each
   of its parts; a map's entry two; a big whole number the digits of its
   bits and 2; a decimal those digits and 16, before its zeros go. A later
   release can count fewer and take more. It cannot count more.
4. **The whole number of `:based-on` is any whole number of fixed width**:
   an Integer, a Short and a Byte are taken beside a long.
5. **`:sender-not-who-signed-in` is now a stray's word**, under which a gate
   keeps a stray's digest, and no longer a refusal's.
6. **JDK 21 or later, for every door and gate**, for as long as the store
   writes a double with the JVM's own function.

Not kept for good, though the report gives them as numbers: the pacing's
64 and 8,192. They are a function's, and nothing calls it.

## The named changes

All in brief A's files and its two proofs. A fix is proposed, not made.

| | Change | Break |
|---|---|---|
| 1 | The literals hold a collection inside a set and as a key, a thing that no gate takes, and each ceiling's number. First, since change 2 edits the path they do not hold | 2 |
| 2 | `text/compare-by-pieces` compares the run that two pieces share as two strings. The sentence on the heaviest things gains a set of vectors of one string each, a map keyed by them and the 17 rows a gate takes; sentence 19 says "over a ceiling" | 1 |
| 3 | A thing of either kind has room under its own number, or else under `:acts`. A pace or a count that is there and is no whole number gives no room. The signature is read to its form | 3 |
| 4 | The form says which parts hold an item's id. `content` renames those, and a row's entity and key alike; not a pick. The sentence holds each | 6 |
| 5 | `declaration/check` gives a stray's word itself, first, and walks the ceilings over the record without the door's five stamps | 4, 5 |
| 6 | `text.clj` tests at load that the JVM writes 2e23 as `2.0E23` | 7 |

Changes 1, 2 and 3 are what the verdict waits on. Changes 4, 5 and 6 are a
few lines each and go with them.

**For brief H and for the callers, not for Sid.**

- **H.** The stray test before the check, until change 5. The check and a
  second digest each make the text of the act: 0.38 s and 0.35 s on the
  heaviest act a gate takes today, 0.15 s and 0.09 s after change 2, where
  the store's note asks about 0.1 s for both. The ceilings as numbers of
  the rules edition, as the first review said: a release that raises one
  gives another answer, on a second run, to a thing that was refused for it
  after reaching a depot without a door. `content-hex` only of a record
  that passed the check.
- **The callers.** The window of the pacing, and a count for each of the
  two kinds: with no count of a kind, `room?` reads it as none sent. Who
  may give the door a sign-in with `:deploy`: the door takes it from any
  caller.
- **Another session's files** (reported, not made). `R4/shapes.md` §5, once
  change 4 is made: which places are written by place. The harness's
  `a_door.clj` on `path2/conformance`: the one change below.

## The harness

On a scratch copy of `path2/conformance` at `aef61567` (a `git archive` of
`proofs`, `deps.edn`, `src-store` and `test-store`, with the worktree's
built `proofs/.lake` and its copies of builds B to F copied beside it).
Nothing on that branch or in its worktree was changed.

1. **Pointed at the tip.** In the copy's `proofs/compare/builds.edn`, `:A`'s
   commit is `c65e9157c5633a8b344939a996787e899e8917ce` and each of its
   twelve files has the SHA-256 of that file at that commit; the copies
   under `proofs/compare/out/builds/A/` are those files, from `git show`.
   Nine of the twelve differ from `945f0dda`; `ids.clj`, `wait.clj` and
   `weight.clj` are the same.
2. **As it stands, it does not load** [run]. The report read this; a run
   says the same:

   ```
   stderr: Syntax error compiling var at (softland/compare/conform/a_door.clj:86:3).
   Unable to resolve var: declaration/rule-checks in this context
   FAILED 11. Brief A's act door and the Lean agree on law 54: …
   ```

3. **With the one change the report names** [run]: the def of `sender-rule`
   is gone (lines 85 and 86), and `id-ok` (line 111) is
   `(nil? (declaration/stray-reason arrived))`. Seed 20261215:

   ```
   23 of sentence 8's histories hold a resend or a foreign id; 906 generated histories from seed 20261215, drawn in: {:foreign 231, :other 246, :resend 211}
   generated, with a resend, another thing or a foreign id drawn in: 906 histories, 10698 acts; 10132 the same on all three, of them 995 under a held id and 413 under an id not the sender's; differ: 0; not built in A: {:cause 335, :reaction-sender 213, :caused-id 16, :reaction-id 2}
   sentence 8's that hold a resend or a foreign id: 23 histories, 64 acts; 58 the same on all three, of them 23 under a held id and 3 under an id not the sender's; differ: 0; not built in A: {:cause 6}
   A-PASSED
   PASSED 11. Brief A's act door and the Lean agree on law 54: the id's check (the sender's half of an act's id is who sent it), the digest of what was sent (the door's stamps and her signature left out), and a resend (the same act under a held id answered again, another thing under it used), on sentence 8's histories that hold a resend or a foreign id and on the generated histories.
   ```

   The counts are those of the branch's last run at `945f0dda`. None of the
   four ways the report named moved a case: the harness's things carry no
   `:based-on`, no number over 256 bits, fewer than 65,536 parts, and name
   no own item.
4. **The whole run** (`proofs/compare/run conform 20261215`, in the copy):
   sentences 1, 3, 4, 5, 6, 8, 9, 10 and 11 PASSED; 7 FAILED on build F's
   table alone, as before; and 2 FAILED in my copy only. Sentence 2 holds
   each copied file against `git show` at its commit, and a `git archive`
   has no repository: every line reads `:at-commit nil`, with `:builds.edn`
   and `:copy` the same hash.

## The first review's scripts again, at the tip

b1 to b6 as the first review has them, on the scratch copy of the tip.

- **b1** (ids, digests, form, signature, pacing). C1: "all one? true". F1:
  `{:refuse :row-says-two-states}`. S1: `:key-malformed` three times, and
  the form refuses the key. L3: the door says `:read-the-act`. P1: no room
  for any of the three; the first is turned away, `:take-its-based-on`. The
  other lines print as they did: I1, I2, I4, L1, L2, C2, C3, C4, F2, F3,
  F4, F5.
- **b2, b4** (a heavy thing under each ceiling). Every heavy input is
  turned away: by `:parts` in 2 to 47 ms, by `:number-bits` in 0.2 ms, by
  `:based-on`'s count, by `:id-text`, or `:take-its-based-on` in 28 ms. The
  three that are appended, 1,024 ids in `:stands-on`, 1,024 in `:ends` and
  the rows of long ids, take 1.5 to 14 ms.
- **b3** (the serialiser in Rama's jar). Both keywords: `:read-the-act`.
  The other six print as they did, each with the digest that the first
  review printed.
- **b5.** B1: Break 4. B2: `:id-text`. B3: a sign-in as of a later point
  than the act's base point is still stamped and passes; no check of the
  core reads it. B4: `2.0E23`.
- **b6.** The thing of 6,280,000 doubles is turned away,
  `:fit-the-ceilings`.

## What was run, what was checked, what was assumed

- **Run.**
  - Both proofs in the worktree at the tip: 42 passed and 40 passed, each
    exit 0; `git status` of the worktree was clean before and is after.
  - The first review's b1 to b6 on a scratch copy of the tip; b3 and b6
    with `-M:store-module` (Rama's jar, no cluster).
  - My scripts r1 to r10, on scratch copies of the tip, of `945f0dda` and
    of a trial copy with change 2.
  - 47 copies of the tip with one change each, both proofs on each
    (`mutate.py`, six at a time; no sentence that holds a time failed on
    any of them).
  - A2's own measuring script (`after.clj` of the report) again.
  - Both proofs under JDK 24.0.1 (`~/.jdks/openjdk-24.0.1`).
  - The harness, as above.
  - No cluster was started and no lock taken. One command of mine was
    refused by the session's settings: it held an `rm` of a scratch folder.
    Nothing was removed; the copy was written over.
- **Read whole,** at the tip: `act.clj`, every file under `door/` but
  `wait.clj`, the door's proof, the report, the brief A2, the first review,
  `R5/sitting-3-answers.md`, `R4/shapes.md`, `src-store/CLAUDE.md`. Of
  `proofs/LAWS.md`: sections A to J and the sixth pass. Of the core at
  `af839ec6`: lines 355 to 534 and 1205 to 1300. Of `door.clj`: its diff
  and lines 196 to 345. Of the act's proof: its sentences on the ids, on
  `:based-on`, on the keyword tables and on a decimal's zeros. Of the
  harness: `a_door.clj`, `a.clj`, `machine.clj`, `run`, `builds.edn`.
- **Not read.** Brief A and its report of 15 December. `R4/forms.md`.
  Sections K and L of the laws. The rest of the act's proof and of the
  core. The callers outside the store.
- **Assumed.**
  - That a depot's record goes through the serialiser as
    `taoensso.nippy/freeze` and `thaw` in Rama's jar do, as the first
    review assumed.
  - That brief H's gate takes the digest of a thing again, as today's gate
    does.
  - What JDK 19 changed in `Double/toString`, and that `HexFormat` came
    with JDK 17: from the JDK's notes as I know them, not run.
  - That the load is the one-minute figure the JVM gives. Some measures
    were taken while it was still falling from my own runs of the proofs:
    the lines say which.
  - The timings are three runs each on one desktop, in one JVM a script.
    The order in which a JVM meets things moves them: the set with letters
    outside the first plane took 446 ms alone and 741 ms after others.

## The runs

Make the scratch copies and run a script from one:

```
S=<a scratch folder>; mkdir -p $S/tip $S/old
git -C /mnt/data/projects/Softland archive c65e9157 src-store test-store deps.edn | tar -x -C $S/tip
git -C /mnt/data/projects/Softland archive 945f0dda src-store test-store deps.edn | tar -x -C $S/old
cd $S/tip && clojure -M:store -e '(load-file "<the script>")'
cd $S/tip && clojure -M:store -e '(def out-file "<a file>") (load-file "<r6 or r7>")'   # then the same in $S/old, or the trial copy
cd $S/tip && clojure -M:store -e '(def only #{:v1-32718}) (load-file "<r3b>")'          # one case, in a JVM of its own
```

The scripts were in this session's scratchpad, which a restart loses. They
are here whole, as they ran; `<scratch>` stands for that folder.

### What each printed

r1, the content digest:

```
--- an own item in each place where the form holds an id
a seat that names the ownership the act starts                 one content? true  | in the content: 0                                            | parse: (:ok)
a lend :from a permission the act gives                        one content? true  | in the content: 0                                            | parse: (:ok)
a narrowing :of a permission the act gives                     one content? true  | in the content: 0                                            | parse: (:ok)
a row whose entity :e is an own item                           one content? true  | in the content: 0                                            | parse: (:ok)
a row whose key :k is an own item                              one content? false | in the content: #uuid "3c1a9faa-8fb7-8a44-9728-f9da42c2db78" | parse: (:ok)
a row whose value :v is an own item                            one content? false | in the content: #uuid "3c1a9faa-8fb7-8a44-9728-f9da42c2db78" | parse: (:ok)
a row that :replaces an own item                               one content? true  | in the content: 0                                            | parse: (:replaces-own-item)
the place [:part <own item>]                                   one content? true  | in the content: [:part 0]                                    | parse: (:ok)
a cover [:part <own item>]                                     one content? true  | in the content: [:part 0]                                    | parse: (:ok)
:ends names an own item                                        one content? true  | in the content: [0]                                          | parse: (:ok)
a voice :under an own item                                     one content? true  | in the content: 0                                            | parse: (:ok)
a challenge :against an own item                               one content? true  | in the content: 0                                            | parse: (:ok)
whose-agent, its :pick the id of an own item                   one content? false | in the content: 0                                            | parse: (:ok)
a setting's value that names an own item                       one content? false | in the content: [#uuid "3c1a9faa-8fb7-8a44-9728-f9da42c2db78"] | parse: (:ok)
--- ids that are nearly its own
a seat that names item 2 of an act of two items                one content? false | in the content: #uuid "8eeac5bc-0f1a-87e3-8c21-5043454920ad" | parse: (:ok)
a seat that names item 1, the owner state itself               one content? true  | in the content: 1                                            | parse: (:ok)
a seat that names item 0 of her act with pick 9                one content? false | in the content: #uuid "45b24503-8467-80c9-b212-6aedac7e6807" | parse: (:ok)
a seat that names item 0 of her act in another lane            one content? false | in the content: #uuid "3af6d08b-6bc0-88a0-92f5-f97c48fe599f" | parse: (:ok)
--- the same act written with facts as a list, and with no :who, :lane or :pick
facts as a list: one content with the vector? true
the proposer leaves :who out: one content with the act as sent? false | what its seat holds then: #uuid "3c1a9faa-8fb7-8a44-9728-f9da42c2db78"
the proposer writes the place 0 where the id goes: a content? nil
--- two acts that do different things, one content? what the content leaves out
Asha's and Zed's owner act, each seating Ben by its own item 0: one content? true
the same owner act in another lane, lane 77: one content? true
a making act from Asha and from Zed (the lane is born with its maker as owner): one content? true
a row from Asha and from Zed (a row's holder is its sender): one content? true
--- the cost of a content
the content digest of an act of 1,024 rows, ms each: 3.10
the content digest of a thing of 200,000 rows, which no ceiling has met: 571 ms true
```

r2, the shapes of `:based-on`:

```
:based-on                                      | the door                                             | the gate's check, had it reached a depot | the form (parse)
of the form: one entry                         | :appended as sent                                    | :ok                                      | :ok
of the form: 0                                 | :appended as sent                                    | :ok                                      | :ok
of the form: 2^62 - 1                          | :appended as sent                                    | :ok                                      | :ok
of the form: empty                             | :appended as sent                                    | :ok                                      | :ok
of the form: nil                               | :appended as sent                                    | :ok                                      | :ok
of the form: 4,096 entries                     | :appended as sent                                    | :ok                                      | :ok
of the form: a sorted map                      | :appended as sent                                    | :ok                                      | :ok
of the form? the number an Integer             | :appended as sent                                    | :ok                                      | :ok
of the form? the number a Short                | :appended as sent                                    | :ok                                      | :ok
of the form? the number a Byte                 | :appended as sent                                    | :ok                                      | :ok
4,097 entries                                  | {:ceiling :based-on, :could-not :fit-the-ceilings}   | :too-many-based-on-for-the-store         | :ok
a list of pairs                                | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a vector of pairs                              | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a set of pairs                                 | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a keyword for an id                            | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a string for an id                             | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a whole number for an id                       | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
nil for an id                                  | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a vector for an id                             | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a negative number                              | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
2^62                                           | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
the greatest long                              | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a ratio                                        | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a double                                       | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a float                                        | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a big whole number, 41N                        | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a BigInteger 41                                | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a decimal, 41M                                 | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
nil for the number                             | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
true for the number                            | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a text for the number                          | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a character for the number                     | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a nested value                                 | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a vector of one number                         | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
an id for the number                           | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a text                                         | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a megabyte of text                             | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a number                                       | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
false                                          | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
an empty vector                                | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
an empty list                                  | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
an empty set                                   | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
an empty text                                  | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a java.util.HashMap                            | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a record                                       | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a list with no end                             | {:ceiling :based-on, :could-not :fit-the-ceilings}   | :too-many-based-on-for-the-store         | :based-on-not-ids-to-whole-numbers
one good entry and one bad                     | {:could-not :take-its-based-on}                      | :based-on-not-ids-to-whole-numbers       | :based-on-not-ids-to-whole-numbers
a keyword that does not read back, as an id    | {:could-not :read-the-act}                           | :malformed                               | :based-on-not-ids-to-whole-numbers
a keyword of 300 letters for the number        | {:ceiling :id-text, :could-not :fit-the-ceilings}    | :id-too-long                             | :based-on-not-ids-to-whole-numbers
left out altogether |  :appended | :ok
4,096 entries of a random id and a random number: door :appended | gate's check :ok | free bits in it: 778240 = 97280 bytes
left out, nil and {}: law 54 digests 3 | content digests 1
```

r3b, heavy things within every ceiling, one JVM (18:52):

```
the ceilings: {:id-text 256, :token-text 65536, :parts 65536, :thing-bytes 25165824, :stands-on 1024, :number-bits 256, :depth 260, :facts 1024, :ends 1024, :based-on 4096, :trailing-zeros 64} | JDK 21.0.13.1 | load 1.69
T v1-32718 a set of 32718 vectors, each of one string of 761 letters of 1 byte(s), alike but for the last six door    652.2    664.5    635.6 ms :appended | walk   32.1 ms nil | gate's check    782.4 ms :value-too-large-for-the-store | load 1.64
T v1-8192 a set of 8192 vectors, each of one string of 3063 letters of 1 byte(s), alike but for the last six door    514.0    512.3    525.3 ms :appended | walk   25.8 ms nil | gate's check    550.2 ms :value-too-large-for-the-store | load 1.59
T v2-32718 a set of 32718 vectors, each of one string of 380 letters of 2 byte(s), alike but for the last six door    350.8    383.6    376.6 ms :appended | walk   17.5 ms nil | gate's check    373.2 ms :value-too-large-for-the-store | load 1.59
T v2-8192 a set of 8192 vectors, each of one string of 1531 letters of 2 byte(s), alike but for the last six door    284.4    283.3    285.1 ms :appended | walk   13.4 ms nil | gate's check    286.9 ms :value-too-large-for-the-store | load 1.62
T v3-32718 a set of 32718 vectors, each of one string of 253 letters of 3 byte(s), alike but for the last six door    532.7    529.3    519.2 ms :appended | walk   20.0 ms nil | gate's check    569.6 ms :value-too-large-for-the-store | load 1.57
T v3-8192 a set of 8192 vectors, each of one string of 1021 letters of 3 byte(s), alike but for the last six door    407.9    412.6    406.7 ms :appended | walk   15.2 ms nil | gate's check    423.7 ms :value-too-large-for-the-store | load 1.57
T v4 a set of 32718 vectors, each of one string of 190 letters outside the first plane (4 bytes, two units), alike door    727.5    738.5    741.2 ms :appended | walk   14.6 ms nil | gate's check    722.8 ms :value-too-large-for-the-store | load 1.52
T m1 a map of 21812 keys, each a vector of one string of 1141 letters alike, to 1        door    684.1    661.5    682.0 ms :appended | walk   48.4 ms nil | gate's check    743.4 ms :value-too-large-for-the-store | load 1.48
T l3 a set of 32718 lists, each of one string of 253 letters of 3 bytes alike (a list is no value: a gate refuses it) door    525.2    519.8    546.8 ms :appended | walk   15.3 ms nil | gate's check     16.3 ms :malformed | load 1.48
T g1 17 rows, each a set of 1900 vectors of one string of 539 letters of 1 byte(s) alike: each value under 1 MiB door    356.6    356.4    357.2 ms :appended | walk   35.4 ms nil | gate's check    405.1 ms :ok | load 1.44
T g3 17 rows, each a set of 1900 vectors of one string of 179 letters of 3 byte(s) alike: each value under 1 MiB door    261.3    263.6    269.7 ms :appended | walk   11.9 ms nil | gate's check    271.8 ms :ok | load 1.44
T g3-one one row, a set of 1900 vectors of one string of 179 letters of 3 bytes alike: under 1 MiB door     15.3     15.2     15.0 ms :appended | walk    0.5 ms nil | gate's check     16.0 ms :ok | load 1.44
T g3-1024 1024 rows, each a set of 28 vectors of one string of 289 letters of 3 bytes alike door    184.5    177.9    166.7 ms :appended | walk   12.7 ms nil | gate's check    181.6 ms :act-too-large-for-the-store | load 1.49
```

r3b, five of them again, each alone in a JVM of its own (19:01; the load
is still falling from the 47 runs of the proofs, which had ended):

```
T v4 a set of 32718 vectors, each of one string of 190 letters outside the first plane (4 bytes, two units), alike door    451.5    446.4    446.2 ms :appended | walk   27.7 ms nil | gate's check    535.6 ms :value-too-large-for-the-store | load 6.21
T v1-32718 a set of 32718 vectors, each of one string of 761 letters of 1 byte(s), alike but for the last six door    644.1    688.4    651.4 ms :appended | walk   32.1 ms nil | gate's check    787.7 ms :value-too-large-for-the-store | load 5.63
T m1 a map of 21812 keys, each a vector of one string of 1141 letters alike, to 1        door    637.1    653.7    646.9 ms :appended | walk   29.3 ms nil | gate's check    791.6 ms :value-too-large-for-the-store | load 5.34
T g1 17 rows, each a set of 1900 vectors of one string of 539 letters of 1 byte(s) alike: each value under 1 MiB door    338.4    338.3    345.8 ms :appended | walk   24.0 ms nil | gate's check    387.0 ms :ok | load 5.34
T v3-32718 a set of 32718 vectors, each of one string of 253 letters of 3 byte(s), alike but for the last six door    327.9    312.0    338.1 ms :appended | walk   23.7 ms nil | gate's check    412.8 ms :value-too-large-for-the-store | load 5.23
```

r3b and the reference line of r3, on the trial copy with change 2:

```
T v1-32718 a set of 32718 vectors, each of one string of 761 letters of 1 byte(s), alike but for the last six door    168.8    158.1    157.2 ms :appended | walk   33.1 ms nil | gate's check    273.2 ms :value-too-large-for-the-store | load 3.65
T m1 a map of 21812 keys, each a vector of one string of 1141 letters alike, to 1        door    131.9    134.3    125.5 ms :appended | walk   29.9 ms nil | gate's check    257.9 ms :value-too-large-for-the-store | load 3.65
T g1 17 rows, each a set of 1900 vectors of one string of 539 letters of 1 byte(s) alike: each value under 1 MiB door     90.8     90.7     92.2 ms :appended | walk   23.4 ms nil | gate's check    166.9 ms :ok | load 3.65
T v4 a set of 32718 vectors, each of one string of 190 letters outside the first plane (4 bytes, two units), alike door    180.7    181.0    169.6 ms :appended | walk   27.5 ms nil | gate's check    264.7 ms :value-too-large-for-the-store | load 3.92
T ref: a set of 65436 strings of 381 letters alike but for the last six                  door    143.4    130.5    137.8 ms :appended | walk   36.1 ms nil | gate's check    262.8 ms :value-too-large-for-the-store | load 3.92
```

r8 and r8b, each ceiling, the turnings away, the pacing's test (19:07):

```
the ceilings: {:id-text 256, :token-text 65536, :parts 65536, :thing-bytes 25165824, :stands-on 1024, :number-bits 256, :depth 260, :facts 1024, :ends 1024, :based-on 4096, :trailing-zeros 64} | JDK 21.0.13.1 | load 1.84
--- each ceiling: a heavy thing just under it
T :facts 1,024 | 1,024 rows, each a set of 30 vectors of one string of 811 letters alike door     32.4     31.1     31.7 ms {:ceiling :parts, :could-not :fit-the-ceilings} | walk   30.3 ms :parts | gate's check - | load 1.84
T :stands-on 1,024 | 1,024 ids                                                           door      1.5      0.6      0.5 ms :appended | walk    0.0 ms nil | gate's check      0.9 ms :ok | load 1.84
T :ends 1,024 | 1,024 ids                                                                door      0.5      0.9      0.8 ms :appended | walk    0.0 ms nil | gate's check      0.4 ms :ok | load 1.84
T :based-on 4,096 | 4,096 entries, each a random id and 2^62 - 1                         door      8.0      7.4      7.4 ms :appended | walk    1.0 ms nil | gate's check      3.4 ms :ok | load 1.84
T :depth 260 | the set of vectors of strings alike, inside 250 vectors                   door    680.2    645.3    680.5 ms :appended | walk   33.6 ms nil | gate's check    752.1 ms :value-too-large-for-the-store | load 2.09
T :id-text 256 | 1,024 rows with an entity and a key of 255 letters                      door      3.3      3.1      3.1 ms :appended | walk    1.1 ms nil | gate's check      5.8 ms :ok | load 2.09
T :token-text 65,536 | a set of 380 keywords of 65,534 letters alike                     door     86.5     86.1     87.0 ms :appended | walk   46.0 ms nil | gate's check    122.2 ms :value-too-large-for-the-store | load 2.09
T :token-text 65,536 | a set of 380 vectors, each of one such keyword                    door    350.4    350.6    350.6 ms :appended | walk   45.9 ms nil | gate's check    391.5 ms :value-too-large-for-the-store | load 2.01
T :number-bits 256 | a set of 65436 whole numbers of 256 bits                            door     83.2     80.7     77.2 ms :appended | walk    4.2 ms nil | gate's check    142.6 ms :value-too-large-for-the-store | load 2.01
T :number-bits 256 | a set of 2044 vectors of 31 such numbers, alike but for the last    door    153.8    131.7    138.3 ms :appended | walk    3.3 ms nil | gate's check    161.6 ms :value-too-large-for-the-store | load 2.01
T :trailing-zeros 64 | a set of 65436 decimals of 256 bits that end in 64 zeros          door    101.9    101.8     84.9 ms :appended | walk    4.3 ms nil | gate's check    122.0 ms :value-too-large-for-the-store | load 2.01
T :parts 65,536 | a set of 65,436 whole numbers of 7 digits                              door     28.8     28.5     27.7 ms :appended | walk    5.5 ms nil | gate's check     40.1 ms :ok | load 2.01
T :thing-bytes | one string of the bytes ceiling's worth                                 door     61.9     64.5     63.0 ms :appended | walk   23.5 ms nil | gate's check     77.1 ms :value-too-large-for-the-store | load 1.93
T :thing-bytes and :parts | a set of 65436 strings of 381 letters alike                  door    138.9    126.3    123.5 ms :appended | walk   35.2 ms nil | gate's check    152.1 ms :value-too-large-for-the-store | load 1.93
T :thing-bytes and :parts | a set of 32718 vectors, each of one string alike             door    635.1    633.5    628.5 ms :appended | walk   32.0 ms nil | gate's check    710.3 ms :value-too-large-for-the-store | load 1.85
--- turned away: how long the door works before it says so
T over :thing-bytes by a little, after the walk has counted 24 MiB: a vector of 65,000 strings door     29.0     32.4     30.8 ms {:ceiling :thing-bytes, :could-not :fit-the-ceilings} | walk   28.5 ms :thing-bytes | gate's check - | load 1.85
T over :parts at its last part: a vector of 65,535 strings of 300 letters and then 200 numbers door     22.6     21.8     21.7 ms {:ceiling :parts, :could-not :fit-the-ceilings} | walk   22.0 ms :parts | gate's check - | load 1.85
T within every ceiling, and half of a surrogate pair in its last string: :read-the-act, after the digest door    614.5    620.5    615.4 ms {:could-not :read-the-act} | walk   30.9 ms nil | gate's check - | load 1.78
Execution error (ArityException) at user/eval1313 (r8.clj:55).
Wrong number of args (1) passed to: clojure.core/mapv

Full report at:
/tmp/clojure-52893479435159132.edn
```

```
the ceilings: {:id-text 256, :token-text 65536, :parts 65536, :thing-bytes 25165824, :stands-on 1024, :number-bits 256, :depth 260, :facts 1024, :ends 1024, :based-on 4096, :trailing-zeros 64} | JDK 21.0.13.1 | load 1.40
T :facts 1,024 | 1,024 rows, each a set of 27 vectors of one string of 901 letters alike door    221.7    212.9    224.5 ms :appended | walk   30.8 ms nil | gate's check    270.5 ms :act-too-large-for-the-store | load 1.40
T within every ceiling, and the function of the base point throws: door, ms [640.9 631.1 639.3] {:could-not :stamp-the-base-point, :appended :nothing}
T within every ceiling, and a :based-on that is not of the form: door, ms [29.9 32.2 32.2] {:could-not :take-its-based-on}
--- the pacing's test of a kind
a plain taking away: :takes-away 11.0 us | one of 2,048 ids: :other 11.9 us | one that carries 24 MiB under a part of its own: :other 11.2 us
```

r9, at 24 MiB and at 16 MiB, on the tip and then on the trial copy:

```
T bytes 25165824: a set of 65436 strings alike                                           door    136.5    130.6    139.4 ms :appended | walk   35.7 ms nil | gate's check    254.7 ms :value-too-large-for-the-store | load 1.61
T bytes 25165824: a set of 32718 vectors, each of one string alike                       door    642.8    643.0    653.3 ms :appended | walk   30.8 ms nil | gate's check    691.5 ms :value-too-large-for-the-store | load 1.56
T bytes 25165824: a set of 32718 vectors, each of one string of letters outside the first plane door    740.4    715.1    720.8 ms :appended | walk   16.5 ms nil | gate's check    734.4 ms :value-too-large-for-the-store | load 1.52
T bytes 25165824: one string                                                             door     79.3     80.7     78.3 ms :appended | walk   33.1 ms nil | gate's check    102.4 ms :value-too-large-for-the-store | load 1.52
T bytes 16777216: a set of 65436 strings alike                                           door    109.5    122.2    108.3 ms :appended | walk   29.3 ms nil | gate's check    152.3 ms :value-too-large-for-the-store | load 1.55
T bytes 16777216: a set of 32718 vectors, each of one string alike                       door    448.3    450.1    463.8 ms :appended | walk   27.7 ms nil | gate's check    486.5 ms :value-too-large-for-the-store | load 1.55
T bytes 16777216: a set of 32718 vectors, each of one string of letters outside the first plane door    510.0    510.0    499.0 ms :appended | walk   11.7 ms nil | gate's check    495.0 ms :value-too-large-for-the-store | load 1.51
T bytes 16777216: one string                                                             door     53.7     56.5     52.6 ms :appended | walk   22.0 ms nil | gate's check     72.9 ms :value-too-large-for-the-store | load 1.51
T 17 rows, each a set of 1900 vectors of one string of 539 letters alike: each value under 1 MiB door    348.3    350.3    350.2 ms :appended | walk   28.4 ms nil | gate's check    377.0 ms :ok | load 1.51
T 11 rows, each a set of 1900 vectors of one string of 539 letters alike: each value under 1 MiB door    222.5    219.0    219.3 ms :appended | walk   16.8 ms nil | gate's check    245.8 ms :ok | load 1.47
```

```
T bytes 25165824: a set of 65436 strings alike                                           door    136.6    126.3    132.9 ms :appended | walk   34.9 ms nil | gate's check    263.5 ms :value-too-large-for-the-store | load 1.47
T bytes 25165824: a set of 32718 vectors, each of one string alike                       door    146.6    127.6    149.0 ms :appended | walk   30.6 ms nil | gate's check    183.2 ms :value-too-large-for-the-store | load 1.47
T bytes 25165824: a set of 32718 vectors, each of one string of letters outside the first plane door    138.4    137.1    130.3 ms :appended | walk   16.7 ms nil | gate's check    147.6 ms :value-too-large-for-the-store | load 1.43
T bytes 25165824: one string                                                             door     77.6     79.2     79.0 ms :appended | walk   33.0 ms nil | gate's check    118.3 ms :value-too-large-for-the-store | load 1.43
T bytes 16777216: a set of 65436 strings alike                                           door    105.7    107.1    104.0 ms :appended | walk   28.9 ms nil | gate's check    150.7 ms :value-too-large-for-the-store | load 1.43
T bytes 16777216: a set of 32718 vectors, each of one string alike                       door    120.1    128.7    136.9 ms :appended | walk   26.8 ms nil | gate's check    150.4 ms :value-too-large-for-the-store | load 1.43
T bytes 16777216: a set of 32718 vectors, each of one string of letters outside the first plane door    128.8    126.0    112.3 ms :appended | walk   13.0 ms nil | gate's check    114.0 ms :value-too-large-for-the-store | load 1.43
T bytes 16777216: one string                                                             door     53.2     52.0     51.2 ms :appended | walk   21.9 ms nil | gate's check     73.2 ms :value-too-large-for-the-store | load 1.40
T 17 rows, each a set of 1900 vectors of one string of 539 letters alike: each value under 1 MiB door     93.6     97.8     94.7 ms :appended | walk   29.3 ms nil | gate's check    144.7 ms :ok | load 1.40
T 11 rows, each a set of 1900 vectors of one string of 539 letters alike: each value under 1 MiB door     68.8     64.8     60.8 ms :appended | walk   18.2 ms nil | gate's check     79.0 ms :ok | load 1.40
```

A2's own `after.clj`, again (19:00):

```
the ceilings: {:id-text 256, :token-text 65536, :parts 65536, :thing-bytes 25165824, :stands-on 1024, :number-bits 256, :depth 260, :facts 1024, :ends 1024, :based-on 4096, :trailing-zeros 64} | JDK 21.0.13.1
measured with: {:parts 65536, :number-bits 256, :thing-bytes 25165824, :trailing-zeros 64}
T one string of the bytes ceiling's worth                                    door     72.0     63.1     63.0 ms :appended | gate's check     78.7 ms :value-too-large-for-the-store
T one string of quotes, half the bytes ceiling's worth                       door     69.6     75.4     70.2 ms :appended | gate's check     86.0 ms :value-too-large-for-the-store
T a vector of whole numbers of 7 digits, the parts' worth                    door      5.5      4.9      4.9 ms :appended | gate's check     61.3 ms :ok
T a set of whole numbers of 7 digits, the parts' worth                       door     47.8     32.2     31.0 ms :appended | gate's check    100.7 ms :ok
T a set of whole numbers of 19 digits, the parts' worth                      door     29.7     29.9     32.3 ms :appended | gate's check     52.5 ms :value-too-large-for-the-store
T a map of whole numbers to whole numbers, the parts' worth                  door     22.9     20.0     19.8 ms :appended | gate's check     64.8 ms :ok
T a set of vectors of 8 zeros, alike but for the last                        door     13.6     10.9      8.8 ms :appended | gate's check     32.2 ms :ok
T a set of vectors of 33 zeros, alike but for the last                       door     23.3     22.0     22.1 ms :appended | gate's check     26.8 ms :ok
T a set of vectors of 64 zeros, alike but for the last                       door     20.1     19.2     19.6 ms :appended | gate's check     25.2 ms :ok
T a set of vectors of 256 zeros, alike but for the last                      door     15.3     15.2     15.6 ms :appended | gate's check     16.9 ms :ok
T a set of vectors of 2048 zeros, alike but for the last                     door     10.7     10.4     10.7 ms :appended | gate's check     12.0 ms :ok
T a map whose keys are vectors of 33 zeros, alike but for the last           door     21.9     22.1     21.5 ms :appended | gate's check     24.4 ms :ok
T a set of strings of 381 letters, alike but for the last five, the parts' worth door    153.4    147.5    148.7 ms :appended | gate's check    190.9 ms :value-too-large-for-the-store
T a vector of doubles, the parts' worth                                      door      7.7      8.0      7.6 ms :appended | gate's check     28.8 ms :value-too-large-for-the-store
T a set of doubles, the parts' worth                                         door     41.8     51.5     42.9 ms :appended | gate's check     56.5 ms :value-too-large-for-the-store
T a vector of 65436 whole numbers of 256 bits                                door     46.6     42.4     63.6 ms :appended | gate's check     60.9 ms :value-too-large-for-the-store
T a set of 65436 whole numbers of 256 bits                                   door     85.7     81.6     80.9 ms :appended | gate's check     95.8 ms :value-too-large-for-the-store
T a vector of 65436 decimals of a 1 and 64 zeros                             door     50.2     61.6     41.6 ms :appended | gate's check     66.5 ms :ok
T a set of 65436 decimals, i and 64 zeros                                    door    102.8    108.1    103.1 ms :appended | gate's check    100.5 ms :ok
T a vector of 65436 decimals of 256 bits that end in 64 zeros                door     56.2     52.6     64.0 ms :appended | gate's check     48.3 ms :value-too-large-for-the-store
T a set of 65436 decimals of 256 bits that end in 64 zeros                   door     90.3    117.8     99.2 ms :appended | gate's check     90.6 ms :value-too-large-for-the-store
T a set of 380 keywords of 65,534 letters                                    door     56.4     57.5     58.2 ms :appended | gate's check     71.7 ms :value-too-large-for-the-store
T 1,024 rows, each a set of whole numbers, the parts' worth                  door     18.1     16.3     14.8 ms :appended | gate's check     30.6 ms :ok
T chains of 255 vectors, the parts' worth                                    door      5.4      5.3      5.3 ms :appended | gate's check     15.0 ms :ok
T over: 14,900,000 one-digit numbers, a frame's worth                        door      3.0      7.3      4.6 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T over: 9,900,000 empty vectors                                              door      3.3      2.5      2.4 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T over: 800 decimals of a 1 and 10,000 zeros, in 800 rows                    door      0.1      0.1      0.1 ms {:ceiling :number-bits, :could-not :fit-the-ceilings} | gate's check -
```

r4, the pacing and the deploy stamp:

```
--- a thing that claims to be one of the two, and what it carries
a taking away, plain                                           kind :takes-away   | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
an "I am here", plain                                          kind :i-am-here    | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
a taking away with 8,000 bytes of anything under :signature    kind :takes-away   | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :unknown-part
an "I am here" with 8,000 bytes of text as its :signature      kind :i-am-here    | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :malformed
a taking away with 9,000 bytes under :signature                kind :other        | room at a pace of zero, a million sent: false | bytes as counted: >9000  | door :appended  | gate's check :malformed
a taking away that ends 160 ids and stands on none             kind :takes-away   | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
a taking away that stands on 150 ids it chose                  kind :takes-away   | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
an "I am here" in a part, where none sits                      kind :i-am-here    | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
an "I am here" from a stranger, in the base's policy           kind :i-am-here    | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
a taking away with :based-on {}                                kind :takes-away   | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
a taking away with :based-on nil                               kind :takes-away   | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
a taking away with one entry of :based-on                      kind :other        | room at a pace of zero, a million sent: false | bytes as counted: <=8192 | door :appended  | gate's check :ok
a taking away whose :ends is a list                            kind :takes-away   | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
a taking away whose :facts is left out                         kind :other        | room at a pace of zero, a million sent: false | bytes as counted: <=8192 | door :appended  | gate's check :malformed
an "I am here" with :ends nil                                  kind :i-am-here    | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
an "I am here" with :ends []                                   kind :i-am-here    | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
an "I am here" whose payload is nil                            kind :other        | room at a pace of zero, a million sent: false | bytes as counted: <=8192 | door :appended  | gate's check :payload-not-of-its-kind
an "I am here" as a sorted map                                 kind :i-am-here    | room at a pace of zero, a million sent: true  | bytes as counted: <=8192 | door :appended  | gate's check :ok
two "I am here" in one act                                     kind :other        | room at a pace of zero, a million sent: false | bytes as counted: <=8192 | door :appended  | gate's check :ok
a making act                                                   kind :makes-a-lane | room at a pace of zero, a million sent: false | bytes as counted: <=8192 | door :appended  | gate's check :ok
a making act whose open holds a second key                     kind :other        | room at a pace of zero, a million sent: false | bytes as counted: <=8192 | door :appended  | gate's check :unknown-part
a making act with a row before its open                        kind :makes-a-lane | room at a pace of zero, a million sent: false | bytes as counted: <=8192 | door :appended  | gate's check :ok
--- the number of its own
the 64th and the 65th taking away in a window, her other acts at a pace of zero: true false
the 65th taking away, when her other acts have room for 1,000 and she has sent 3: false
the same 65th with one entry of :based-on, so that it is paced as any act: true :other
the 65th "I am here", when her other acts have room; and with a row beside it: false true
a taking away that ends 400 ids, paced as any act, at a pace of zero for her acts: :other false
the most ids a taking away can end and still be of its kind, with no signature and one :stands-on: 176
--- counts and paces that cannot be read
sent is nil                                    room for a taking away: true
sent holds no count of the kind                room for a taking away: true
sent's count is a text                         room for a taking away: false
the pace's number for the kind is 64.0         room for a taking away: true
the pace's number for the kind is 64N          room for a taking away: true
the pace's number for the kind is a text       room for a taking away: true
the pace's number for the kind is -1           room for a taking away: false
the pace is nil                                room for a taking away: false
the pace is nil, 63 sent                       room for a taking away: true
her other acts: a pace of 10.0 for :acts, a million sent: true | a pace of 10N: true | no :acts in the pace: true
--- what one person can write under the two numbers, in one window, at a pace of zero
one taking away of 160 ids with her signature: kind :takes-away | door :appended | bytes of its record's one text: 7777 | 64 of them and 64 "I am here" of 8,192 bytes: 1048576 bytes
--- the deploy stamp: what the form takes in the place of a sign-in way
verifier :deploy                      door :appended                          | gate's check :ok
verifier :deploy                      door :appended                          | gate's check :ok
verifier :Deploy                      door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier :deploy/deploy               door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier :softland.store/deploy       door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier :deploy                      door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier deploy                       door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier "deploy"                     door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier :system                      door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier :google                      door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier nil                          door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier true                         door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier 0                            door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier #uuid "00000000-0000-0000-0000-000000000000" door :appended                          | gate's check :ok
verifier #uuid "00000000-0000-0000-0000-000000000028" door :appended                          | gate's check :ok
verifier [:deploy]                    door {:could-not :stamp-the-sign-in}    | gate's check :-
verifier #{:deploy}                   door {:could-not :stamp-the-sign-in}    | gate's check :-
--- :deploy, on what record
her act in her lane, a part                      door :appended  | a stray? nil                        | gate's check :ok
an owner act in another lane, not the base       door :appended  | a stray? nil                        | gate's check :ok
from an agent                                    door :appended  | a stray? nil                        | gate's check :ok
from :system, in the base's policy               door :appended  | a stray? nil                        | gate's check :ok
as of base point 999,999                         door :appended  | a stray? nil                        | gate's check :ok
a sign-in that names another party than :who     door :appended  | a stray? :sender-not-who-signed-in  | gate's check :ok
```

r6, the corpus on both trees, compared by `r6-compare.py`:

```
lines: 17093 | the same on both trees: 13567
the faster paths: lines of 'strip' that differ: 0 of 4000 | lines of 'keyword' that differ: 0 of 6000
things: 7093 | taken at 945f0dda: 1472 | taken at the tip: 619

== WIDENED at the door: turned away at 945f0dda, appended at the tip: 2
      1  door {:could-not :stamp-the-sign-in} | stray nil | check :malformed | => | door :appended | stray nil | check :ok   e.g. her act on a depot with a sign-in whose verifier is :deploy
      1  door {:could-not :stamp-the-sign-in} | stray nil | check :malformed | => | door :appended | stray :sender-not-who-signed-in | check :ok   e.g. her act on a depot with a sign-in of :system by :deploy

== WIDENED for a gate that tests for a stray and then checks: not taken at 945f0dda, taken at the tip: 0

== WIDENED in the check alone: refused at 945f0dda, :ok at the tip: 21
     19  door appended | stray nil | check :sender-not-who-signed-in | => | door appended | stray :sender-not-who-signed-in | check :ok   e.g. one challenge, sent by Zed signed in as Zed, under Asha's :who
      1  door {:could-not :stamp-the-sign-in} | stray nil | check :malformed | => | door :appended | stray nil | check :ok   e.g. her act on a depot with a sign-in whose verifier is :deploy
      1  door {:could-not :stamp-the-sign-in} | stray nil | check :malformed | => | door :appended | stray :sender-not-who-signed-in | check :ok   e.g. her act on a depot with a sign-in of :system by :deploy

== WIDENED in the form alone (parse): refused at 945f0dda, :ok at the tip: 0

== WIDENED in the stray test: a stray at 945f0dda, none at the tip: 0

== WIDENED in the pacing: no room at 945f0dda, room at the tip, under one of four windows: 0

== MOVED: law 54's digest of a thing appended on both trees: 0

== MOVED: the one text of a thing: 0

== MOVED: the content digest: 29
     27  door appended | stray nil | check :row-says-no-state | => | door appended | stray nil | check :row-says-no-state   e.g. a row with :v nil
      1  door appended | stray nil | check :ok | => | door appended | stray nil | check :row-says-two-states   e.g. a row with :v nil and :is :hide
      1  door appended | stray nil | check :ok | => | door appended | stray nil | check :payload-not-of-its-kind   e.g. a key of small order

== NARROWED: taken at 945f0dda, not at the tip: 853
    690  door appended | stray nil | check :ok | => | door {:could-not :take-its-based-on} | stray nil | check :based-on-not-ids-to-whole-numbers   e.g. :based-on a text
    158  door appended | stray nil | check :ok | => | door {:ceiling :number-bits, :could-not :fit-the-ceilings} | stray nil | check :number-or-keyword-too-long   e.g. a number of 257 bits
      2  door appended | stray nil | check :ok | => | door {:ceiling :id-text, :could-not :fit-the-ceilings} | stray nil | check :id-too-long   e.g. :based-on an id to a keyword of 300 letters
      1  door appended | stray nil | check :ok | => | door appended | stray nil | check :row-says-two-states   e.g. a row with :v nil and :is :hide
      1  door appended | stray nil | check :ok | => | door {:ceiling :parts, :could-not :fit-the-ceilings} | stray nil | check :too-many-parts-for-the-store   e.g. a vector of 70,000 numbers
      1  door appended | stray nil | check :ok | => | door appended | stray nil | check :payload-not-of-its-kind   e.g. a key of small order

the pacing's kind moved: {(':i-am-here', ':other'): 165, (':takes-away', ':other'): 3}
```

r7, on the tip and on the trial copy: each wrote 3,000 lines, and the
SHA-256 of them all is `7963d1bdaf5e46508fa825d47218bae16db5d31052819ff04c9b4354f0574670`
on both; `cmp` finds no difference. r6 on the trial copy: `cmp` with the
tip's 17,093 lines finds none.

r10, the edge of a ceiling, at `945f0dda` and at the tip:

```
the ceilings: {:thing-bytes 25165824}
a string of 25165588 letters (the most within the bytes is 25165588 ): door :appended | the gate's check of the record: :thing-too-large-for-the-store | bytes of the record's text: 25166036
a string of 25165438 letters (the most within the bytes is 25165588 ): door :appended | the gate's check of the record: :thing-too-large-for-the-store | bytes of the record's text: 25165886
a string of 25165288 letters (the most within the bytes is 25165588 ): door :appended | the gate's check of the record: :value-too-large-for-the-store | bytes of the record's text: 25165736
65,000 doubles 1.5 and one string: the longest string within the ceiling has 24905570 letters; the thing's text is then 25165830 bytes | one with 1,000 letters more: door {:ceiling :thing-bytes, :could-not :fit-the-ceilings} | its text: 25166830 bytes, the ceiling 25165824
```

```
the ceilings: {:parts 65536, :thing-bytes 25165824}
a vector of 65511 numbers (the most within the parts is 65511 ): door :appended | the gate's check of the record: :too-many-parts-for-the-store
a vector of 65503 numbers (the most within the parts is 65511 ): door :appended | the gate's check of the record: :too-many-parts-for-the-store
a vector of 65496 numbers (the most within the parts is 65511 ): door :appended | the gate's check of the record: :too-many-parts-for-the-store
a vector of 65495 numbers (the most within the parts is 65511 ): door :appended | the gate's check of the record: :ok
a string of 25165573 letters (the most within the bytes is 25165573 ): door :appended | the gate's check of the record: :thing-too-large-for-the-store | bytes of the record's text: 25166021
a string of 25165423 letters (the most within the bytes is 25165573 ): door :appended | the gate's check of the record: :thing-too-large-for-the-store | bytes of the record's text: 25165871
a string of 25165273 letters (the most within the bytes is 25165573 ): door :appended | the gate's check of the record: :value-too-large-for-the-store | bytes of the record's text: 25165721
65,000 doubles 1.5 and one string: the longest string within the ceiling has 23540550 letters; the thing's text is then 23800810 bytes | one with 1,000 letters more: door {:ceiling :thing-bytes, :could-not :fit-the-ceilings} | its text: 23801810 bytes, the ceiling 25165824
```

`mutate.py`, the 47 changes:

```
47 changes, each on its own copy of the tip; 30 fail a proof, 17 pass both

PASS BOTH PROOFS (17):
  [22] text: a vector inside a set or a key opens <                                           act proof 42/42  door proof 40/40
  [23] text: a set inside a set or a key opens #<                                             act proof 42/42  door proof 40/40
  [24] text: a set inside a set or a key is not sorted                                        act proof 42/42  door proof 40/40
  [25] text: a map inside a set or a key opens <                                              act proof 42/42  door proof 40/40
  [26] text: a map inside a set or a key is not sorted                                        act proof 42/42  door proof 40/40
  [27] text: the space between the parts of a long collection inside a set -> ,               act proof 42/42  door proof 40/40
  [28] text: a list opens < (a list is no value)                                              act proof 42/42  door proof 40/40
  [29] text: #other -> #Other (a class no gate takes)                                         act proof 42/42  door proof 40/40
  [30] text: #keyword -> #Keyword (a keyword that does not read back)                         act proof 42/42  door proof 40/40
  [31] text: #bytes -> #Bytes                                                                 act proof 42/42  door proof 40/40
  [32] text: NaN's text                                                                       act proof 42/42  door proof 40/40
  [37] content: a row's key renamed too (:plain-key among the id leaves)                      act proof 42/42  door proof 40/40
  [41] ceiling: :number-bits 256 -> 257                                                       act proof 42/42  door proof 40/40
  [42] ceiling: :parts 65536 -> 65537                                                         act proof 42/42  door proof 40/40
  [43] ceiling: :thing-bytes one more                                                         act proof 42/42  door proof 40/40
  [44] ceiling: a double counts 23, not 24                                                    act proof 42/42  door proof 40/40
  [45] pacing: free-bytes 8192 -> 8193                                                        act proof 42/42  door proof 40/40

FAIL A PROOF (30), with the first words of each sentence that failed:
  [00] id: the first word softland/id/ -> softland/ID/ (the review's)                         act proof 41/42  door proof 39/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [01] digest: SHA-256 -> SHA-512/256 (the review's)                                          act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [02] text: #uuid -> #id (the review's)                                                      act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [03] id: its hash SHA-256 -> SHA-512/256                                                    act proof 41/42  door proof 39/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [04] id: the colon after an input's count -> ;                                              act proof 41/42  door proof 39/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [05] id: the word run -> Run                                                                act proof 41/42  door proof 40/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
  [06] id: the word item -> Item                                                              act proof 41/42  door proof 40/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
  [07] id: the version nibble 8 -> 7                                                          act proof 40/42  door proof 39/40
        FAILED each id is 16 bytes, written as a UUID of version 8 with its variant s
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [08] id: the second 16 bytes of the hash                                                    act proof 41/42  door proof 39/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [09] id: a keyword input without its colon                                                  act proof 41/42  door proof 39/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [10] party: the word run. -> Run.                                                           act proof 41/42  door proof 40/40
        FAILED an agent's and a run's party is its kind and its id: the id comes back
  [11] party: the word agent. -> Agent.                                                       act proof 39/42  door proof 37/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
        FAILED an agent's and a run's party is its kind and its id: the id comes back
        FAILED [A 11] Each kind of edition 1 goes in and comes out; a stored rule, a
        FAILED An item that the act itself starts is named in its content by its plac
        FAILED the sign-in outcome is stamped as its caller gave it in its one form:
        FAILED [A 20] The door asks nothing about standing: an act from a sender with
  [12] the base's pick 0 -> 1                                                                 act proof 41/42  door proof 39/40
        FAILED the ids of this edition, fixed for good: an act's, a lane's, an agent'
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [13] text: a BigInt's N -> n                                                                act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [14] text: a BigInteger's N -> n                                                            act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [15] text: a decimal's M -> m                                                               act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [16] text: a decimal keeps its zeros                                                        act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [17] text: nil -> null                                                                      act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [18] text: zero 0.0 -> 0                                                                    act proof 42/42  door proof 39/40
        FAILED The text of a double is the JVM's Double/toString, which since JDK 19
  [19] text: a set at the top of a walk opens #<                                              act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [20] text: a set at the top of a walk is not sorted                                         act proof 42/42  door proof 39/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
  [21] text: a map at the top of a walk is not sorted by its keys                             act proof 42/42  door proof 37/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
        FAILED [A 12] Law 54's digest is of what she sent: the same act through two d
        FAILED [A 21] A signature over law 54's digest by a key is accepted for that
  [33] text: a key and its value parted by two spaces, at the top of a walk                   act proof 42/42  door proof 38/40
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
        FAILED the door's digest is 32 bytes, as 64 hex digits, and the gate's weight
  [34] digest: her signature inside what was sent                                             act proof 42/42  door proof 38/40
        FAILED [A 12] Law 54's digest is of what she sent: the same act through two d
        FAILED [A 21] A signature over law 54's digest by a key is accepted for that
  [35] content: without :version                                                              act proof 41/42  door proof 38/40
        FAILED the four fields that the content digest covers, in order
        FAILED The bytes kept for good are held to literals (B4): the base's id; her
        FAILED [A 13] The content digest is the same for two acts that differ only in
  [36] content: an own item's place counted from 1                                            act proof 42/42  door proof 39/40
        FAILED An item that the act itself starts is named in its content by its plac
  [38] key: one y of order 8 off the list                                                     act proof 42/42  door proof 39/40
        FAILED A key of small order is no key: the fourteen texts of 32 bytes whose y
  [39] form: :based-on up to 2^63 - 1                                                         act proof 41/42  door proof 40/40
        FAILED [A 9] :based-on is a map from a 16-byte id to a whole number from 0 to
  [40] stamp: any keyword for the sign-in way                                                 act proof 42/42  door proof 38/40
        FAILED the sign-in outcome is stamped as its caller gave it in its one form:
        FAILED The sign-in way of a sign-in is the id of a sign-in way or the word :d
  [46] pacing: 64 takings away -> 65                                                          act proof 42/42  door proof 39/40
        FAILED [A 22] The pacing leaves room for an act that only takes away and for
```

The first review's b1 and b5 at the tip:

```
I1 two keywords, one printed text: ":person.a/b" ":person.a/b" equal? false | one lane id? true | one act id? true | made-from? of the other: true | usable at the door: false true | a party: nil nil
I2 the join: a keyword that holds the framing of the next input: false | an act's id against an item's from the same two UUIDs and 3: false
I3 a :who that is a UUID, at the door: :appended | at the gate: :who-not-a-party
I4 the making act of a lane and the lane, one sender and one pick: act id #uuid "9a7326d0-bb6e-8f56-b185-ff97e29529c2" lane id #uuid "f553f0df-4fb6-8148-a8b7-99ae26cf822c"
L1 law 54's digest of one act written another way; each is parsed to the same one form:
    facts as a list | same law-54 digest: false | same content digest: true | same parse: true
    :ends left out | same law-54 digest: false | same content digest: true | same parse: true
    :ends nil | same law-54 digest: false | same content digest: true | same parse: true
    :based-on left out | same law-54 digest: false | same content digest: true | same parse: true
    :version 1N | same law-54 digest: false | same content digest: true | same parse: true
    :version (int 1) | same law-54 digest: true | same content digest: true | same parse: true
    a row's :v 1.0M and 1.00M | same law-54 digest: true | the two print 1.0M 1.00M
L2 two things that differ in a symbol: door :appended :appended | one law-54 digest? true | gate: :unknown-part
L3 a value that is a keyword with no namespace and a slash in its name: door {:could-not :read-the-act} | digest of the thing as sent equals digest of the thing with the keyword read back from its text? false | gate's check of each: :malformed :ok
C1 an owner act that seats Ben, the same change: parse :ok | content digest, Asha pick 2: 4411903299a0 | Asha pick 3: 4411903299a0 | Zed pick 2: 4411903299a0 | all one? true
   Zed sends Asha's content as it was agreed to: one digest? false | is its new seat an item of Zed's act? false
C2 the same two ends in another order: one content digest? false
C3 one content, ten picks of two senders: digests 1
C4 a content that no rule takes still has a digest: two states in a row true | the policy outside the base true
F1 a row with :v nil and the slot: {:refuse :row-says-two-states}
F2 a row whose entity is in the store's namespace: :ok | a part in it: :ok
F3 a given permission to :anyone with write and give: :ok
F4 two sign-in ways in one act of the policy: :ok
F5 the first act of the base with no sign-in outcome to stamp: {:could-not :stamp-the-sign-in}
S1 a public key that is the point of order 1, one signature, three digests: :key-malformed :key-malformed :key-malformed | the form takes the key: :payload-not-of-its-kind
P1 at a pace of zero, after a million acts in the window: room for an act that only ends and carries 1 MB in :based-on: false :other | door: {:could-not :take-its-based-on} | gate's form: :malformed
   room for a thing under the key of an "I am here" that holds 1 MB: false | door: :appended | gate's form: :payload-not-of-its-kind
   room for a thing that is no act, with :facts [] and :ends [1]: false | door: :appended | gate's form: :unknown-version
```

```
B1 Zed's thing under Asha's :who, lane and pick: door :appended | a stray? :sender-not-who-signed-in | the gate's check: :ok | its act id is the id of Asha's own act: true | one digest? false | Asha's own act, alone: :ok
   Zed sends Asha's act itself, bit for bit, before she does: gate's check :ok | one id and one digest with hers? true
B2 a marked key of 60,000 letters, in a setting's value: door {:ceiling :id-text, :could-not :fit-the-ceilings} | gate's check: :malformed | the same keyword as a row's key: door {:ceiling :id-text, :could-not :fit-the-ceilings}
B3 a sign-in as of base point 999 on an act stamped at base point 1: door [:appended {:base-point 1, :signed-in {:who :person.asha, :verifier #uuid "00000000-0000-0000-0000-000000000028", :at 999}}] | gate's check: :ok
B4 Double/toString of 2e23 on this JVM 21.0.13.1 : 2.0E23 | law 54's digest of an act that holds it: 510bbda916e0
```

b2, b4, b3 and b6 at the tip:

```
T facts: 1,024 rows, each a set of 2,990 whole numbers       door      16.4 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T stands-on: 1,024 ids                                       door       1.8 ms :appended | gate's check       3.4 ms :ok
T ends: 1,024 ids                                            door       1.5 ms :appended | gate's check       0.9 ms :ok
T based-on: 4,096 entries, each 1,530 doubles                door      43.2 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T depth: 32,000 chains of 255 vectors in one value           door       3.2 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T id-text: 1,024 rows with an entity and a key of 255 letters door      14.0 ms :appended | gate's check      15.9 ms :ok
T token-text: a set of 380 keywords of 65,535 letters        door       0.1 ms {:ceiling :id-text, :could-not :fit-the-ceilings} | gate's check -
T number-bits: 383 whole numbers of 217,706 bits             door       0.2 ms {:ceiling :number-bits, :could-not :fit-the-ceilings} | gate's check -
T number-bits, as rows: 17 rows of 16 such numbers           door       0.2 ms {:ceiling :number-bits, :could-not :fit-the-ceilings} | gate's check -
T trailing-zeros: 383 decimals of 65,500 digits, 64 zeros    door       0.2 ms {:ceiling :number-bits, :could-not :fit-the-ceilings} | gate's check -
T trailing-zeros: 446,000 decimals, a 1 and 64 zeros (a frame's worth) door       0.1 ms {:ceiling :based-on, :could-not :fit-the-ceilings} | gate's check -
T trailing-zeros: 8,700,000 such decimals (the bytes ceiling's worth) door       0.1 ms {:ceiling :based-on, :could-not :fit-the-ceilings} | gate's check -
T thing-bytes: one string of 25,164,000 letters              door      27.8 ms {:could-not :take-its-based-on} | gate's check -
T thing-bytes: a set of 3,100,000 whole numbers of 7 digits  door       0.1 ms {:ceiling :based-on, :could-not :fit-the-ceilings} | gate's check -
T thing-bytes: a set of 2,890 vectors of 2,890 zeros, alike but for the last door      10.8 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
H Clojure's hash of the 383 decimals of 65,500 digits: 660.5 ms; of the 446,000 small ones: 897.8 ms
```

```
T based-on: 4,096 entries, each 1,520 doubles                        door       7.4 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T based-on: one entry that holds 6,280,000 doubles                   door       2.7 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T based-on: one entry, a set of 3,100,000 whole numbers of 7 digits  door      20.5 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T trailing-zeros: 446,000 decimals of a 1 and 64 zeros (a frame's worth) door      46.8 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T trailing-zeros: 8,300,000 such decimals (the bytes ceiling's worth) door       4.5 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T over thing-bytes, fits a frame: 14,900,000 one-digit numbers       door       2.3 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
T over thing-bytes, fits a frame: 9,900,000 empty vectors            door       2.9 ms {:ceiling :parts, :could-not :fit-the-ceilings} | gate's check -
```

```
N a keyword with no namespace and a slash in its name | door: :read-the-act
N a keyword with a space in its name | door: :read-the-act
N an Integer | door: appended, digest ba7d73404711 | after the serialiser: 7 java.lang.Integer | the gate's digest of what the depot gives: ba7d73404711 | one digest? true | gate's check before: [:ok "7"] after: [:ok "7"]
N a BigInteger | door: appended, digest 17f519599b96 | after the serialiser: 7 java.math.BigInteger | the gate's digest of what the depot gives: 17f519599b96 | one digest? true | gate's check before: [:ok "7"] after: [:ok "7"]
N a decimal 1.00M | door: appended, digest f8fc74b10499 | after the serialiser: 1.00M java.math.BigDecimal | the gate's digest of what the depot gives: f8fc74b10499 | one digest? true | gate's check before: [:ok "1M"] after: [:ok "1M"]
N a sorted map | door: appended, digest 473bb06b481a | after the serialiser: {:a 2, :b 1} clojure.lang.PersistentTreeMap | the gate's digest of what the depot gives: 473bb06b481a | one digest? true | gate's check before: [:ok "{:a 2 :b 1}"] after: [:ok "{:a 2 :b 1}"]
N a subvector | door: appended, digest c170468de437 | after the serialiser: [2 3] clojure.lang.PersistentVector | the gate's digest of what the depot gives: c170468de437 | one digest? true | gate's check before: [:ok "[2 3]"] after: [:ok "[2 3]"]
N a list in a value | door: appended, digest 002998cd573e | after the serialiser: (1 2) clojure.lang.PersistentList | the gate's digest of what the depot gives: 002998cd573e | one digest? true | gate's check before: :malformed after: :malformed
```

```
Z the ceiling: 25165824 | door: :fit-the-ceilings | bytes of the thing's one text: 3 | bytes as the serialiser in Rama's jar writes it: 5
```

The trial of change 2, as a diff of `src-store/softland/store/door/text.clj`
against the tip (on a scratch copy only):

```diff
--- tip/src-store/softland/store/door/text.clj	2026-12-16 18:40:48.000000000 +0530
+++ fix/src-store/softland/store/door/text.clj	2026-12-16 19:02:05.878450988 +0530
@@ -361,11 +361,15 @@
         (and pb (== ib (.length pb))) (recur pa ia (next-piece! sb) 0)
         (nil? pa) (if (nil? pb) 0 -1)
         (nil? pb) 1
-        :else (let [ca (.charAt pa ia)
-                    cb (.charAt pb ib)]
-                (if (= ca cb)
-                  (recur pa (inc ia) pb (inc ib))
-                  (- (int ca) (int cb))))))))
+        ;; RA2's trial, on a scratch copy only: the run that the two pieces share is compared by
+        ;; the JDK, as two strings are, and not one character at a time.
+        :else (let [n (min (- (.length pa) ia) (- (.length pb) ib))
+                    c (if (and (zero? ia) (zero? ib) (== n (.length pa)) (== n (.length pb)))
+                        (.compareTo pa pb)
+                        (.compareTo (.substring pa (int ia) (int (+ ia n))) (.substring pb (int ib) (int (+ ib n)))))]
+                (if (zero? c)
+                  (recur pa (+ ia n) pb (+ ib n))
+                  c))))))

 (defn- compare-texts
   "The texts of two made texts compared as two strings are: by their UTF-16
```

### The scripts

<details><summary>h.clj: the door's whole step and the gate's check on one thing, with the load (loaded by r3b, r8, r8b, r9)</summary>

```clojure
;; RA2's harness: the door's whole step and the gate's check on one thing at a time,
;; with the machine's load beside each measure. Loaded by the measuring scripts.
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.ceilings :as ceilings]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.digest :as digest]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.text :as text])
(import '[java.util UUID] '[java.math BigDecimal BigInteger])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def zed :person.zed)
(def lane (ids/lane-id asha (u 1)))
(def base {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(defn in-a-row [v] (assoc base :facts [{:e :n :k :t :v v}]))
(defn ms [f] (let [t0 (System/nanoTime) got (f)] [(/ (- (System/nanoTime) t0) 1e6) got]))
(defn through
  ([thing] (through thing asha))
  ([thing who] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who who :verifier (u 40) :at 0}})))
(defn said [ready] (if (:could-not ready) (dissoc ready :appended) :appended))
(defn gate [ready] (if (:could-not ready) :- (let [c (declaration/check (:thing ready))] (if (contains? c :ok) :ok (:refuse c)))))
(defn load1 [] (format "%.2f" (.getSystemLoadAverage (java.lang.management.ManagementFactory/getOperatingSystemMXBean))))
(defn run
  "One thing: the door's whole step three times after one to warm, a full GC before each; the gate's
  check once; the walk of the ceilings alone; the bytes of the thing's one text when it was appended."
  [label make]
  (System/gc)
  (let [thing (make)
        _ (through thing)
        times (mapv (fn [_] (System/gc) (first (ms #(through thing)))) (range 3))
        ready (through thing)
        [walk-ms over] (ms #(ceilings/over thing))
        [gate-ms checked] (if (:could-not ready) [nil nil] (ms #(declaration/check (:thing ready))))]
    (println (format "T %-86s door %8.1f %8.1f %8.1f ms %s | walk %6.1f ms %s | gate's check %s | load %s"
                     label (times 0) (times 1) (times 2) (pr-str (said ready)) walk-ms (pr-str over)
                     (if gate-ms (format "%8.1f ms %s" gate-ms (if (contains? checked :ok) ":ok" (pr-str (:refuse checked)))) "-")
                     (load1)))
    (flush)))
(dotimes [_ 300] (through base) (declaration/check (:thing (through base))))
(println "the ceilings:" (pr-str ceilings/ceilings) "| JDK" (System/getProperty "java.version") "| load" (load1))
```

</details>

<details><summary>r1.clj: the content digest</summary>

```clojure
;; RA2, N1: the content digest, for an act that names an item of its own, in each place the form
;; holds an id; ids that are nearly its own; and a search for two acts with one content.
(require '[softland.store.act :as act]
         '[softland.store.door.digest :as digest]
         '[softland.store.door.ids :as ids])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha) (def ben :person.ben) (def zed :person.zed)
(def lane (ids/lane-id asha (u 1)))
(defn own [who pick i] (ids/item-id (ids/act-id who lane pick) i))
(defn say [& xs] (println (apply print-str xs)) (flush))
(def senders [[asha (u 2)] [asha (u 3)] [zed (u 2)]])
(defn act-of [who pick place facts & {:as more}]
  (merge {:version 1 :who who :lane lane :pick pick :place place :stands-on [(u 3)] :facts facts} more))
(defn three
  "The content digests of one act from Asha with pick 2, Asha with pick 3 and Zed with pick 2; `make`
  takes the sender, her pick and the id of the act's own item i."
  [label make at]
  (let [acts (mapv (fn [[who pick]] (make who pick (fn [i] (own who pick i)))) senders)
        hexes (mapv digest/content-hex acts)
        parsed (mapv #(let [p (act/parse %)] (if (contains? p :ok) :ok (:refuse p))) acts)]
    (say (format "%-62s one content? %-5s | in the content: %-44s | parse: %s"
                 label (and (every? some? hexes) (apply = hexes)) (pr-str (get-in (act/content (first acts)) at)) (pr-str (distinct parsed))))))

(say "--- an own item in each place where the form holds an id")
(let [seats (fn [o] {:softland.store/owner-state
                     {:seats [{:ownership (u 33) :person asha :weight 1} {:ownership o :person ben :weight 1}]
                      :T 2 :counting :weights :signatures false
                      :voice {:dies-with-state true :taken-back true :lent false}
                      :stops-clock :any-taken-act-on-the-fixed-path}})
      own-ship {:softland.store/ownership {:person ben}}
      given {:softland.store/given {:holder ben :covers [:part :notes] :see true :from (u 30)}}]
  (three "a seat that names the ownership the act starts" (fn [w p o] (act-of w p [:fixed-path] [own-ship (seats (o 0))])) [:facts 1 :softland.store/owner-state :seats 1 :ownership])
  (three "a lend :from a permission the act gives" (fn [w p o] (act-of w p [:part :notes] [given {:softland.store/lent {:holder ben :covers [:part :notes] :see true :from (o 0)}}])) [:facts 1 :softland.store/lent :from])
  (three "a narrowing :of a permission the act gives" (fn [w p o] (act-of w p [:part :notes] [given {:softland.store/narrowing {:of (o 0) :to {:covers [:part :notes] :see true}}}])) [:facts 1 :softland.store/narrowing :of])
  (three "a row whose entity :e is an own item" (fn [w p o] (act-of w p [:part :notes] [given {:e (o 0) :k :why :v "asked"}])) [:facts 1 :e])
  (three "a row whose key :k is an own item" (fn [w p o] (act-of w p [:part :notes] [given {:e :doc :k (o 0) :v "asked"}])) [:facts 1 :k])
  (three "a row whose value :v is an own item" (fn [w p o] (act-of w p [:part :notes] [given {:e :doc :k :granted :v (o 0)}])) [:facts 1 :v])
  (three "a row that :replaces an own item" (fn [w p o] (act-of w p [:part :notes] [given {:e :doc :k :granted :v 1 :replaces (o 0)}])) [:facts 1 :replaces])
  (three "the place [:part <own item>]" (fn [w p o] (act-of w p [:part (o 0)] [given])) [:place])
  (three "a cover [:part <own item>]" (fn [w p o] (act-of w p [:part :notes] [(assoc-in given [:softland.store/given :covers] [:part (o 0)])])) [:facts 0 :softland.store/given :covers])
  (three ":ends names an own item" (fn [w p o] (act-of w p [:part :notes] [given] :ends [(o 0)])) [:ends])
  (three "a voice :under an own item" (fn [w p o] (act-of w p [:fixed-path] [(seats (u 34)) {:softland.store/voice {:agrees-to (apply str (repeat 64 "a")) :under (o 0)}}])) [:facts 1 :softland.store/voice :under])
  (three "a challenge :against an own item" (fn [w p o] (act-of w p [:fixed-path] [own-ship {:softland.store/challenge {:against (o 0)}}])) [:facts 1 :softland.store/challenge :against])
  (three "whose-agent, its :pick the id of an own item" (fn [w p o] (act-of w p [:part :notes] [{:softland.store/whose-agent {:agent (ids/party :agent (ids/agent-id w (o 0))) :pick (o 0)}}])) [:facts 0 :softland.store/whose-agent :pick])
  (three "a setting's value that names an own item" (fn [w p o] (act-of w p [:fixed-path] [given {:softland.store/setting {:name :builds-on :value [(o 0)]}}])) [:facts 1 :softland.store/setting :value])

  (say "--- ids that are nearly its own")
  (three "a seat that names item 2 of an act of two items" (fn [w p o] (act-of w p [:fixed-path] [own-ship (seats (o 2))])) [:facts 1 :softland.store/owner-state :seats 1 :ownership])
  (three "a seat that names item 1, the owner state itself" (fn [w p o] (act-of w p [:fixed-path] [own-ship (seats (o 1))])) [:facts 1 :softland.store/owner-state :seats 1 :ownership])
  (three "a seat that names item 0 of her act with pick 9" (fn [w p o] (act-of w p [:fixed-path] [own-ship (seats (own w (u 9) 0))])) [:facts 1 :softland.store/owner-state :seats 1 :ownership])
  (three "a seat that names item 0 of her act in another lane" (fn [w p o] (act-of w p [:fixed-path] [own-ship (seats (ids/item-id (ids/act-id w (u 77) p) 0))])) [:facts 1 :softland.store/owner-state :seats 1 :ownership])

  (say "--- the same act written with facts as a list, and with no :who, :lane or :pick")
  (let [a (act-of asha (u 2) [:fixed-path] [own-ship (seats (own asha (u 2) 0))])]
    (say "facts as a list: one content with the vector?" (= (digest/content-hex a) (digest/content-hex (update a :facts #(apply list %)))))
    (say "the proposer leaves :who out: one content with the act as sent?" (= (digest/content-hex a) (digest/content-hex (dissoc a :who)))
         "| what its seat holds then:" (pr-str (get-in (act/content (dissoc a :who)) [:facts 1 :softland.store/owner-state :seats 1 :ownership])))
    (say "the proposer writes the place 0 where the id goes: a content?" (pr-str (digest/content-hex (assoc-in a [:facts 1 :softland.store/owner-state :seats 1 :ownership] 0)))))

  (say "--- two acts that do different things, one content? what the content leaves out")
  (let [a (act-of asha (u 2) [:fixed-path] [own-ship (seats (own asha (u 2) 0))])
        b (act-of zed (u 5) [:fixed-path] [own-ship (seats (own zed (u 5) 0))])
        other-lane (assoc a :lane (u 77) :facts [own-ship (seats (ids/item-id (ids/act-id asha (u 77) (u 2)) 0))])]
    (say "Asha's and Zed's owner act, each seating Ben by its own item 0: one content?" (= (digest/content-hex a) (digest/content-hex b)))
    (say "the same owner act in another lane, lane 77: one content?" (= (digest/content-hex a) (digest/content-hex other-lane))))
  (let [making (fn [who pick] (act-of who pick [:fixed-path] [{:softland.store/open {}}] :stands-on []))]
    (say "a making act from Asha and from Zed (the lane is born with its maker as owner): one content?"
         (= (digest/content-hex (making asha (u 2))) (digest/content-hex (making zed (u 2))))))
  (let [row (fn [who pick] (act-of who pick [:part :notes] [{:e :n :k :t :v "x"}]))]
    (say "a row from Asha and from Zed (a row's holder is its sender): one content?"
         (= (digest/content-hex (row asha (u 2))) (digest/content-hex (row zed (u 2)))))))

(say "--- the cost of a content")
(let [facts (vec (map (fn [i] {:e (keyword (str "n" i)) :k :t :v i}) (range 1024)))
      a (act-of asha (u 2) [:part :notes] facts)]
  (dotimes [_ 20] (digest/content-hex a))
  (let [t0 (System/nanoTime)] (dotimes [_ 20] (digest/content-hex a))
    (say "the content digest of an act of 1,024 rows, ms each:" (format "%.2f" (/ (- (System/nanoTime) t0) 2e7)))))
(let [facts (vec (map (fn [i] {:e (keyword (str "n" i)) :k :t :v i}) (range 200000)))
      a (act-of asha (u 2) [:part :notes] facts)
      t0 (System/nanoTime) d (digest/content-hex a)]
  (say "the content digest of a thing of 200,000 rows, which no ceiling has met:" (format "%.0f ms" (/ (- (System/nanoTime) t0) 1e6)) (some? d)))
(shutdown-agents)
```

</details>

<details><summary>r2.clj: the shapes of :based-on</summary>

```clojure
;; RA2, N2: every shape of :based-on that is not a map from a 16-byte id to a whole number from 0 to
;; 2^62 - 1 of at most 4,096 entries. For each: what the door does, what the gate's check says of the
;; same thing had it reached a depot without a door, and what the form says.
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.digest :as digest]
         '[softland.store.door.ids :as ids])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def lane (ids/lane-id asha (u 1)))
(def sign-in {:who asha :verifier (u 40) :at 12})
(def her-act {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
              :facts [{:e :note-17 :k :title :v "Groceries"}]})
(defn through [thing] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in sign-in}))
(defn stamped [x] (assoc x :act-id (ids/act-id asha lane (u 2)) :door-time 1 :rules-edition 1 :base-point 0 :signed-in sign-in))
(defn word [ready] (if (:could-not ready) (dissoc ready :appended) :appended))
(defn verdict [c] (if (contains? c :ok) :ok (:refuse c)))
(defrecord Seen [a])
(def two62 4611686018427387904)
(def shapes
  [["of the form: one entry" {(u 61) 41}]
   ["of the form: 0" {(u 61) 0}]
   ["of the form: 2^62 - 1" {(u 61) (dec two62)}]
   ["of the form: empty" {}]
   ["of the form: nil" nil]
   ["of the form: 4,096 entries" (into {} (map (fn [i] [(u (+ 1000 i)) i])) (range 4096))]
   ["of the form: a sorted map" (sorted-map (u 61) 41 (u 62) 0)]
   ["of the form? the number an Integer" {(u 61) (int 41)}]
   ["of the form? the number a Short" {(u 61) (short 41)}]
   ["of the form? the number a Byte" {(u 61) (byte 41)}]
   ["4,097 entries" (into {} (map (fn [i] [(u (+ 1000 i)) i])) (range 4097))]
   ["a list of pairs" (list [(u 61) 41])]
   ["a vector of pairs" [[(u 61) 41]]]
   ["a set of pairs" #{[(u 61) 41]}]
   ["a keyword for an id" {:fact-61 41}]
   ["a string for an id" {"00000000-0000-0000-0000-00000000003d" 41}]
   ["a whole number for an id" {61 41}]
   ["nil for an id" {nil 41}]
   ["a vector for an id" {[(u 61)] 41}]
   ["a negative number" {(u 61) -1}]
   ["2^62" {(u 61) two62}]
   ["the greatest long" {(u 61) Long/MAX_VALUE}]
   ["a ratio" {(u 61) 1/2}]
   ["a double" {(u 61) 41.0}]
   ["a float" {(u 61) (float 41)}]
   ["a big whole number, 41N" {(u 61) 41N}]
   ["a BigInteger 41" {(u 61) (biginteger 41)}]
   ["a decimal, 41M" {(u 61) 41M}]
   ["nil for the number" {(u 61) nil}]
   ["true for the number" {(u 61) true}]
   ["a text for the number" {(u 61) "41"}]
   ["a character for the number" {(u 61) \a}]
   ["a nested value" {(u 61) {:seen [1 2 3]}}]
   ["a vector of one number" {(u 61) [41]}]
   ["an id for the number" {(u 61) (u 62)}]
   ["a text" "the morning's list"]
   ["a megabyte of text" (apply str (repeat 1000000 "x"))]
   ["a number" 41]
   ["false" false]
   ["an empty vector" []]
   ["an empty list" ()]
   ["an empty set" #{}]
   ["an empty text" ""]
   ["a java.util.HashMap" (doto (java.util.HashMap.) (.put (u 61) 41))]
   ["a record" (->Seen 1)]
   ["a list with no end" (repeat 1)]
   ["one good entry and one bad" {(u 61) 41 (u 62) "x"}]
   ["a keyword that does not read back, as an id" {(keyword nil "x/y") 1}]
   ["a keyword of 300 letters for the number" {(u 61) (keyword (apply str (repeat 300 "k")))}]])
(println (format "%-46s | %-52s | %-40s | %s" ":based-on" "the door" "the gate's check, had it reached a depot" "the form (parse)"))
(doseq [[label b] shapes]
  (let [thing (assoc her-act :based-on b)
        ready (through thing)
        kept (when-not (:could-not ready) (identical? b (:based-on (:thing ready))))]
    (println (format "%-46s | %-52s | %-40s | %s" label
                     (str (pr-str (word ready)) (when kept " as sent"))
                     (pr-str (verdict (declaration/check (stamped thing))))
                     (pr-str (verdict (act/parse thing)))))))
(println "left out altogether | " (pr-str (word (through her-act))) "|" (pr-str (verdict (declaration/check (stamped her-act)))))
;; What a :based-on of the form still holds: bits that nothing reads, in a taken act.
(let [r (java.util.Random. 7)
      full (assoc her-act :based-on (into {} (map (fn [_] [(UUID. (.nextLong r) (.nextLong r)) (bit-and (.nextLong r) (dec two62))])) (range 4096)))
      ready (through full)]
  (println "4,096 entries of a random id and a random number: door" (pr-str (word ready)) "| gate's check" (pr-str (verdict (declaration/check (:thing ready))))
           "| free bits in it:" (* 4096 (+ 128 62)) "=" (quot (* 4096 (+ 128 62)) 8) "bytes"))
;; Three ways of writing no :based-on, three digests of what was sent.
(println "left out, nil and {}: law 54 digests" (count (set (map digest/hex-of [her-act (assoc her-act :based-on nil) (assoc her-act :based-on {})])))
         "| content digests" (count (set (map digest/content-hex [her-act (assoc her-act :based-on nil) (assoc her-act :based-on {})]))))
(shutdown-agents)
```

</details>

<details><summary>r3b.clj: heavy things within every ceiling</summary>

```clojure
;; RA2, N3, second pass: the sizes set so that each thing is within the bytes ceiling as the walk
;; counts it. `(def only #{...})` before the load runs only the cases named, each in a JVM of its own.
(load-file "<scratch>/scripts/h.clj")
(def P (- (long (:parts ceilings/ceilings)) 100))
(def B (- (long (:thing-bytes ceilings/ceilings)) 4000))
(def NB (long (:number-bits ceilings/ceilings)))
(def chosen (when-let [v (resolve 'user/only)] @v))
(defn alike [c n i] (str (apply str (repeat (- n 6) c)) (format "%06d" i)))
(defn case! [k label make] (when (or (nil? chosen) (contains? chosen k)) (run (str (name k) " " label) make)))
(defn in-vectors [c bytes-each n]
  ;; each vector of one string costs the walk: 1 in the set, 3 for the vector, 1 for its part, 2 quotes
  (let [S (quot (- (quot B n) 8) bytes-each)]
    [S #(in-a-row (into #{} (map (fn [i] [(alike c S i)])) (range n)))]))
(doseq [[k c bytes-each] [[:v1 "s" 1] [:v2 "é" 2] [:v3 "任" 3]]
        n [(quot P 2) 8192]]
  (let [[S make] (in-vectors c bytes-each n)]
    (case! (keyword (str (name k) "-" n)) (str "a set of " n " vectors, each of one string of " S " letters of " bytes-each " byte(s), alike but for the last six") make)))
(let [n (quot P 2) S (quot (- (quot B n) 8) 4)]
  (case! :v4 (str "a set of " n " vectors, each of one string of " S " letters outside the first plane (4 bytes, two units), alike")
         #(in-a-row (into #{} (map (fn [i] [(alike "😀" S i)])) (range n)))))
(let [n (quot P 3) S (- (quot B n) 12)]
  (case! :m1 (str "a map of " n " keys, each a vector of one string of " S " letters alike, to 1")
         #(in-a-row (into {} (map (fn [i] [[(alike "s" S i)] 1])) (range n)))))
(let [n (quot P 2) S (quot (- (quot B n) 8) 3)]
  (case! :l3 (str "a set of " n " lists, each of one string of " S " letters of 3 bytes alike (a list is no value: a gate refuses it)")
         #(in-a-row (into #{} (map (fn [i] (list (alike "任" S i)))) (range n)))))
;; What a gate takes: 17 rows, each value under 1 MiB of text.
(doseq [[k c bytes-each] [[:g1 "s" 1] [:g3 "任" 3]]]
  (let [rows 17 n 1900 S (quot (- (quot 1040000 n) 8) bytes-each)]
    (case! k (str rows " rows, each a set of " n " vectors of one string of " S " letters of " bytes-each " byte(s) alike: each value under 1 MiB")
           #(assoc base :facts (mapv (fn [r] {:e (keyword (str "n" r)) :k :t :v (into #{} (map (fn [i] [(alike c S i)])) (range n))}) (range rows))))))
;; One row of 1 MiB of that shape, and 1,024 rows that fill the parts.
(let [n 1900 S (quot (- (quot 1040000 n) 8) 3)]
  (case! :g3-one (str "one row, a set of " n " vectors of one string of " S " letters of 3 bytes alike: under 1 MiB")
         #(in-a-row (into #{} (map (fn [i] [(alike "任" S i)])) (range n)))))
(let [rows 1024 n 28 S (quot (- (quot (quot B rows) n) 8) 3)]
  (case! :g3-1024 (str rows " rows, each a set of " n " vectors of one string of " S " letters of 3 bytes alike")
         #(assoc base :facts (mapv (fn [r] {:e (keyword (str "n" r)) :k :t :v (into #{} (map (fn [i] [(alike "任" S i)])) (range n))}) (range rows)))))
(shutdown-agents)
```

</details>

<details><summary>r8.clj and r8b.clj: each ceiling, the turnings away, the pacing's test (r8's first row was over the parts, and its last lines had a fault of mine: r8b holds them again)</summary>

```clojure
;; RA2, N3: for each ceiling, the heaviest thing just under it that I could make, and the door's whole
;; step on it; then the slowest ways of being turned away; then what the pacing's test of a kind costs.
(load-file "<scratch>/scripts/h.clj")
(require '[softland.store.door.pacing :as pacing])
(def P (- (long (:parts ceilings/ceilings)) 100))
(def B (- (long (:thing-bytes ceilings/ceilings)) 4000))
(def NB (long (:number-bits ceilings/ceilings)))
(defn alike [c n i] (str (apply str (repeat (- n 6) c)) (format "%06d" i)))
(defn big [i] (.add (.shiftLeft BigInteger/ONE (int (dec NB))) (BigInteger/valueOf (inc (* 2 i)))))
(def ten-64 (.pow BigInteger/TEN 64))
(defn vectors-of-strings [n] (let [S (- (quot B n) 8)] (into #{} (map (fn [i] [(alike "s" S i)])) (range n))))

(println "--- each ceiling: a heavy thing just under it")
(let [rows 1024 n 30 S (- (quot (quot B rows) n) 8)]
  (run (str ":facts 1,024 | 1,024 rows, each a set of " n " vectors of one string of " S " letters alike")
       #(assoc base :facts (mapv (fn [r] {:e (keyword (str "n" r)) :k :t :v (into #{} (map (fn [i] [(alike "s" S i)])) (range n))}) (range rows)))))
(run ":stands-on 1,024 | 1,024 ids" #(assoc base :stands-on (mapv u (range 1024))))
(run ":ends 1,024 | 1,024 ids" #(assoc base :ends (mapv u (range 1024))))
(let [r (java.util.Random. 7)]
  (run ":based-on 4,096 | 4,096 entries, each a random id and 2^62 - 1"
       #(assoc base :based-on (into {} (map (fn [_] [(UUID. (.nextLong r) (.nextLong r)) 4611686018427387903])) (range 4096)))))
(run ":depth 260 | the set of vectors of strings alike, inside 250 vectors"
     #(in-a-row (loop [v (vectors-of-strings (quot (- P 300) 2)) d 0] (if (< d 250) (recur [v] (inc d)) v))))
(run ":id-text 256 | 1,024 rows with an entity and a key of 255 letters"
     #(assoc base :facts (mapv (fn [i] {:e (keyword (str (apply str (repeat 250 "e")) i)) :k (keyword (apply str (repeat 255 "k"))) :v 1}) (range 1024))))
(run ":token-text 65,536 | a set of 380 keywords of 65,534 letters alike"
     #(in-a-row (into #{} (map (fn [i] (keyword (format "%s%05d" (apply str (repeat 65529 "v")) i)))) (range 380))))
(run ":token-text 65,536 | a set of 380 vectors, each of one such keyword"
     #(in-a-row (into #{} (map (fn [i] [(keyword (format "%s%05d" (apply str (repeat 65529 "v")) i))])) (range 380))))
(let [n (min P (quot B (+ 5 (long (* NB 0.30103)))))]
  (run (str ":number-bits 256 | a set of " n " whole numbers of 256 bits") #(in-a-row (into #{} (map big) (range n)))))
(let [L 31 n (quot P (inc L))]
  (run (str ":number-bits 256 | a set of " n " vectors of 31 such numbers, alike but for the last")
       #(in-a-row (into #{} (map (fn [i] (conj (vec (repeat (dec L) (big 0))) (big (inc i))))) (range n)))))
(let [n (min P (quot B (+ 17 (+ 2 (long (* NB 0.30103))))))]
  (run (str ":trailing-zeros 64 | a set of " n " decimals of 256 bits that end in 64 zeros")
       #(in-a-row (into #{} (map (fn [i] (BigDecimal. (.multiply ten-64 (.add (.shiftLeft BigInteger/ONE (int (- NB 215))) (BigInteger/valueOf (inc (* 10 i)))))))) (range n)))))
(run ":parts 65,536 | a set of 65,436 whole numbers of 7 digits" #(in-a-row (into #{} (range 1000000 (+ 1000000 P)))))
(run ":thing-bytes | one string of the bytes ceiling's worth" #(in-a-row (apply str (repeat B "b"))))
(let [S (- (quot B P) 3)]
  (run (str ":thing-bytes and :parts | a set of " P " strings of " S " letters alike") #(in-a-row (into #{} (map (fn [i] (alike "s" S i))) (range P)))))
(run (str ":thing-bytes and :parts | a set of " (quot P 2) " vectors, each of one string alike") #(in-a-row (vectors-of-strings (quot P 2))))

(println "--- turned away: how long the door works before it says so")
(run "over :thing-bytes by a little, after the walk has counted 24 MiB: a vector of 65,000 strings"
     #(in-a-row (mapv (fn [i] (alike "s" 388 i)) (range 65000))))
(run "over :parts at its last part: a vector of 65,535 strings of 300 letters and then 200 numbers"
     #(in-a-row (into (mapv (fn [i] (alike "s" 300 i)) (range 65400)) (range 200))))
(run "within every ceiling, and half of a surrogate pair in its last string: :read-the-act, after the digest"
     #(in-a-row (conj (vectors-of-strings (- (quot P 2) 2)) ["a\ud834"])))
(let [thing (in-a-row (vectors-of-strings (quot P 2)))
      give (fn [point] (additions/prepared thing {:door-time 5 :base-point point :signed-in {:who asha :verifier (u 40) :at 0}}))]
  (give (fn [_] 1))
  (println "T within every ceiling, and the function of the base point throws: :stamp-the-base-point, after the digest: door"
           (mapv (fn [_] (format "%.1f" (first (ms #(give (fn [_] (throw (ex-info "away" {}))))))))) (range 3))
           (pr-str (said (give (fn [_] (throw (ex-info "away" {}))))))))

(println "--- the pacing's test of a kind")
(let [ending (assoc base :facts [] :ends [(u 5)])
      big-ending (assoc ending :ends (mapv #(u (+ 100 %)) (range 1024)) :stands-on (mapv #(u (+ 5000 %)) (range 1024)))
      heavy (assoc (in-a-row (vectors-of-strings (quot P 2))) :facts [] :ends [(u 5)] :wish (vectors-of-strings 1000))
      each (fn [x] (dotimes [_ 200] (pacing/kind-of-act x))
             (let [t0 (System/nanoTime)] (dotimes [_ 1000] (pacing/kind-of-act x)) (format "%.1f us" (/ (- (System/nanoTime) t0) 1e6))))]
  (println "a plain taking away:" (pacing/kind-of-act ending) (each ending)
           "| one of 2,048 ids:" (pacing/kind-of-act big-ending) (each big-ending)
           "| one that carries megabytes under a part of its own:" (pacing/kind-of-act heavy) (each heavy)))
(shutdown-agents)
```

```clojure
;; RA2: the rest of r8 (its :facts row was over the parts, and its last lines had a fault of mine).
(load-file "<scratch>/scripts/h.clj")
(require '[softland.store.door.pacing :as pacing])
(def P (- (long (:parts ceilings/ceilings)) 100))
(def B (- (long (:thing-bytes ceilings/ceilings)) 4000))
(defn alike [c n i] (str (apply str (repeat (- n 6) c)) (format "%06d" i)))
(defn vectors-of-strings [n] (let [S (- (quot B n) 8)] (into #{} (map (fn [i] [(alike "s" S i)])) (range n))))
(let [rows 1024 n 27 S (- (quot (quot B rows) n) 9)]
  (run (str ":facts 1,024 | 1,024 rows, each a set of " n " vectors of one string of " S " letters alike")
       #(assoc base :facts (mapv (fn [r] {:e (keyword (str "n" r)) :k :t :v (into #{} (map (fn [i] [(alike "s" S i)])) (range n))}) (range rows)))))
(let [thing (in-a-row (vectors-of-strings (quot P 2)))
      give (fn [point] (additions/prepared thing {:door-time 5 :base-point point :signed-in {:who asha :verifier (u 40) :at 0}}))
      throws (fn [_] (throw (ex-info "away" {})))]
  (give (fn [_] 1))
  (println "T within every ceiling, and the function of the base point throws: door, ms"
           (mapv (fn [_] (format "%.1f" (first (ms #(give throws))))) (range 3)) (pr-str (dissoc (give throws) :lane))))
(let [thing (assoc (in-a-row (vectors-of-strings (quot P 2))) :based-on {(u 1) "x"})]
  (through thing)
  (println "T within every ceiling, and a :based-on that is not of the form: door, ms"
           (mapv (fn [_] (format "%.1f" (first (ms #(through thing))))) (range 3)) (pr-str (said (through thing)))))
(println "--- the pacing's test of a kind")
(let [ending (assoc base :facts [] :ends [(u 5)])
      big-ending (assoc ending :ends (mapv #(u (+ 100 %)) (range 1024)) :stands-on (mapv #(u (+ 5000 %)) (range 1024)))
      heavy (assoc ending :wish (vectors-of-strings (quot P 2)))
      each (fn [x] (dotimes [_ 200] (pacing/kind-of-act x))
             (let [t0 (System/nanoTime)] (dotimes [_ 1000] (pacing/kind-of-act x)) (format "%.1f us" (/ (- (System/nanoTime) t0) 1e6))))]
  (println "a plain taking away:" (pacing/kind-of-act ending) (each ending)
           "| one of 2,048 ids:" (pacing/kind-of-act big-ending) (each big-ending)
           "| one that carries 24 MiB under a part of its own:" (pacing/kind-of-act heavy) (each heavy)))
(shutdown-agents)
```

</details>

<details><summary>r9.clj: at 24 MiB and at 16 MiB</summary>

```clojure
;; RA2: the heaviest things at the bytes ceiling of today and at 16 MiB, to say what each number costs.
;; Run on the tip and on the trial copy. Nothing is changed: the ceiling is set for this run alone.
(load-file "<scratch>/scripts/h.clj")
(def P (- (long (:parts ceilings/ceilings)) 100))
(defn alike [c n i] (str (apply str (repeat (- n 6) c)) (format "%06d" i)))
(doseq [bytes [25165824 16777216]]
  (with-redefs [ceilings/ceilings (assoc ceilings/ceilings :thing-bytes bytes)]
    (let [B (- bytes 4000) n (quot P 2)]
      (run (str "bytes " bytes ": a set of " P " strings alike")
           #(in-a-row (let [S (- (quot B P) 3)] (into #{} (map (fn [i] (alike "s" S i))) (range P)))))
      (run (str "bytes " bytes ": a set of " n " vectors, each of one string alike")
           #(in-a-row (let [S (- (quot B n) 8)] (into #{} (map (fn [i] [(alike "s" S i)])) (range n)))))
      (run (str "bytes " bytes ": a set of " n " vectors, each of one string of letters outside the first plane")
           #(in-a-row (let [S (quot (- (quot B n) 8) 4)] (into #{} (map (fn [i] [(alike "😀" S i)])) (range n)))))
      (run (str "bytes " bytes ": one string")
           #(in-a-row (apply str (repeat B "b")))))))
;; what a gate takes: rows of 1 MiB, 17 of them and 11 of them
(doseq [rows [17 11]]
  (let [n 1900 S (- (quot 1040000 n) 8)]
    (run (str rows " rows, each a set of " n " vectors of one string of " S " letters alike: each value under 1 MiB")
         #(assoc base :facts (mapv (fn [r] {:e (keyword (str "n" r)) :k :t :v (into #{} (map (fn [i] [(alike "s" S i)])) (range n))}) (range rows))))))
(shutdown-agents)
```

</details>

<details><summary>r4.clj: the pacing and the deploy stamp</summary>

```clojure
;; RA2, N6 and the deploy stamp.
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.ceilings :as ceilings]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.pacing :as pacing]
         '[softland.store.door.text :as text])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha) (def zed :person.zed)
(def lane (ids/lane-id asha (u 1)))
(def sign-in {:who asha :verifier (u 40) :at 12})
(def her-act {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
              :facts [{:e :note-17 :k :title :v "Groceries"}]})
(defn through ([thing] (through thing sign-in))
  ([thing s] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in s})))
(defn word [ready] (if (:could-not ready) (dissoc ready :appended) :appended))
(defn gate [ready] (if (:could-not ready) :- (let [c (declaration/check (:thing ready))] (if (contains? c :ok) :ok (:refuse c)))))
(defn say [& xs] (println (apply print-str xs)) (flush))
(def ending (assoc her-act :facts [] :ends [(u 5)]))
(def here (assoc her-act :place [:fixed-path] :facts [{:softland.store/i-am-here {}}]))
(def flood {:acts 1000000 :lanes-made 0})
(def zero {:acts 0 :lanes-made 0})

(say "--- a thing that claims to be one of the two, and what it carries")
(doseq [[label thing]
        [["a taking away, plain" ending]
         ["an \"I am here\", plain" here]
         ["a taking away with 8,000 bytes of anything under :signature" (assoc ending :signature {:junk (apply str (repeat 7600 "x"))})]
         ["an \"I am here\" with 8,000 bytes of text as its :signature" (assoc here :signature (apply str (repeat 7600 "x")))]
         ["a taking away with 9,000 bytes under :signature" (assoc ending :signature (apply str (repeat 9000 "x")))]
         ["a taking away that ends 160 ids and stands on none" (assoc ending :stands-on [] :ends (mapv #(u (+ 100 %)) (range 160)))]
         ["a taking away that stands on 150 ids it chose" (assoc ending :stands-on (mapv #(u (+ 100 %)) (range 150)))]
         ["an \"I am here\" in a part, where none sits" (assoc here :place [:part :notes])]
         ["an \"I am here\" from a stranger, in the base's policy" (assoc here :who zed :lane ids/base-lane :place [:policy])]
         ["a taking away with :based-on {}" (assoc ending :based-on {})]
         ["a taking away with :based-on nil" (assoc ending :based-on nil)]
         ["a taking away with one entry of :based-on" (assoc ending :based-on {(u 1) 0})]
         ["a taking away whose :ends is a list" (assoc ending :ends (list (u 5)))]
         ["a taking away whose :facts is left out" (dissoc ending :facts)]
         ["an \"I am here\" with :ends nil" (assoc here :ends nil)]
         ["an \"I am here\" with :ends []" (assoc here :ends [])]
         ["an \"I am here\" whose payload is nil" (assoc here :facts [{:softland.store/i-am-here nil}])]
         ["an \"I am here\" as a sorted map" (assoc here :facts [(sorted-map :softland.store/i-am-here {})])]
         ["two \"I am here\" in one act" (assoc here :facts [{:softland.store/i-am-here {}} {:softland.store/i-am-here {}}])]
         ["a making act" (assoc her-act :place [:fixed-path] :facts [{:softland.store/open {}}])]
         ["a making act whose open holds a second key" (assoc her-act :place [:fixed-path] :facts [{:softland.store/open {} :x 1}])]
         ["a making act with a row before its open" (assoc her-act :place [:fixed-path] :facts [{:e :n :k :t :v 1} {:softland.store/open {}}])]]]
  (let [ready (through thing (assoc sign-in :who (:who thing)))]
    (say (format "%-62s kind %-13s | room at a pace of zero, a million sent: %-5s | bytes as counted: %-6s | door %-10s | gate's check %s"
                 label (pacing/kind-of-act thing) (pacing/room? thing flood zero)
                 (if (ceilings/small? thing 8192) "<=8192" (if (ceilings/small? thing 9000) "<=9000" ">9000"))
                 (pr-str (word ready)) (pr-str (gate ready))))))

(say "--- the number of its own")
(say "the 64th and the 65th taking away in a window, her other acts at a pace of zero:"
     (pacing/room? ending {:acts 0 :takes-away 63} zero) (pacing/room? ending {:acts 0 :takes-away 64} zero))
(say "the 65th taking away, when her other acts have room for 1,000 and she has sent 3:"
     (pacing/room? ending {:acts 3 :takes-away 64} {:acts 1000}))
(say "the same 65th with one entry of :based-on, so that it is paced as any act:"
     (pacing/room? (assoc ending :based-on {(u 1) 0}) {:acts 3 :takes-away 64} {:acts 1000})
     (pacing/kind-of-act (assoc ending :based-on {(u 1) 0})))
(say "the 65th \"I am here\", when her other acts have room; and with a row beside it:"
     (pacing/room? here {:acts 3 :i-am-here 64} {:acts 1000})
     (pacing/room? (update here :facts conj {:e :n :k :t :v 1}) {:acts 3 :i-am-here 64} {:acts 1000}))
(say "a taking away that ends 400 ids, paced as any act, at a pace of zero for her acts:"
     (pacing/kind-of-act (assoc ending :ends (mapv #(u (+ 100 %)) (range 400))))
     (pacing/room? (assoc ending :ends (mapv #(u (+ 100 %)) (range 400))) {:acts 0} zero))
(say "the most ids a taking away can end and still be of its kind, with no signature and one :stands-on:"
     (last (filter #(= :takes-away (pacing/kind-of-act (assoc ending :ends (mapv (fn [i] (u (+ 100 i))) (range %))))) (range 1 400))))

(say "--- counts and paces that cannot be read")
(doseq [[label sent pace]
        [["sent is nil" nil zero]
         ["sent holds no count of the kind" {:acts 1000000} zero]
         ["sent's count is a text" {:takes-away "64"} zero]
         ["the pace's number for the kind is 64.0" {:takes-away 1000000} {:acts 0 :takes-away 64.0}]
         ["the pace's number for the kind is 64N" {:takes-away 1000000} {:acts 0 :takes-away 64N}]
         ["the pace's number for the kind is a text" {:takes-away 1000000} {:acts 0 :takes-away "64"}]
         ["the pace's number for the kind is -1" {:takes-away 0} {:acts 0 :takes-away -1}]
         ["the pace is nil" {:takes-away 1000000} nil]
         ["the pace is nil, 63 sent" {:takes-away 63} nil]]]
  (say (format "%-46s room for a taking away: %s" label (pacing/room? ending sent pace))))
(say "her other acts: a pace of 10.0 for :acts, a million sent:" (pacing/room? her-act {:acts 1000000} {:acts 10.0})
     "| a pace of 10N:" (pacing/room? her-act {:acts 1000000} {:acts 10N})
     "| no :acts in the pace:" (pacing/room? her-act {:acts 1000000} {}))

(say "--- what one person can write under the two numbers, in one window, at a pace of zero")
(let [big-ending (assoc ending :stands-on [] :ends (mapv #(u (+ 100 %)) (range 160)) :signature {:key (u 71) :bytes (apply str (repeat 128 "a"))})
      ready (through big-ending)]
  (say "one taking away of 160 ids with her signature: kind" (pacing/kind-of-act big-ending) "| door" (pr-str (word ready))
       "| bytes of its record's one text:" (text/utf8-count (text/text (:thing ready)))
       "| 64 of them and 64 \"I am here\" of 8,192 bytes:" (* 128 8192) "bytes"))

(say "--- the deploy stamp: what the form takes in the place of a sign-in way")
(doseq [v [:deploy (keyword "deploy") :Deploy :deploy/deploy :softland.store/deploy (keyword "deploy ") 'deploy "deploy" :system :google nil true 0 (u 0) (u 40) [:deploy] #{:deploy}]]
  (let [ready (through her-act (assoc sign-in :verifier v))]
    (say (format "verifier %-28s door %-34s | gate's check %s" (pr-str v) (pr-str (word ready)) (pr-str (gate ready))))))
(say "--- :deploy, on what record")
(doseq [[label thing s]
        [["her act in her lane, a part" her-act {:who asha :verifier :deploy :at 0}]
         ["an owner act in another lane, not the base" (assoc her-act :place [:fixed-path] :facts [{:softland.store/ownership {:person zed}}]) {:who asha :verifier :deploy :at 0}]
         ["from an agent" (assoc her-act :who (ids/party :agent (ids/agent-id asha (u 7)))) {:who (ids/party :agent (ids/agent-id asha (u 7))) :verifier :deploy :at 0}]
         ["from :system, in the base's policy" (assoc her-act :who :system :lane ids/base-lane :place [:policy] :stands-on [] :facts [{:softland.store/piece {:piece :sign-in-way :value :google}}]) {:who :system :verifier :deploy :at 0}]
         ["as of base point 999,999" her-act {:who asha :verifier :deploy :at 999999}]
         ["a sign-in that names another party than :who" her-act {:who zed :verifier :deploy :at 0}]]]
  (let [ready (through thing s)]
    (say (format "%-48s door %-10s | a stray? %-26s | gate's check %s" label (pr-str (word ready)) (pr-str (declaration/stray-reason (:thing ready))) (pr-str (gate ready))))))
(shutdown-agents)
```

</details>

<details><summary>r6.clj and r6-compare.py: one corpus through both trees</summary>

```clojure
;; RA2: one corpus, run on the tree at 945f0dda and on the tip; the two outputs are then compared
;; line by line. Each line: a label, then what the tree does with the thing. Only functions that both
;; trees have are called. `(def out-file "...")` before the load names the file written.
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.digest :as digest]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.pacing :as pacing]
         '[softland.store.door.signature :as signature]
         '[softland.store.door.text :as text])
(import '[java.util UUID Random] '[java.math BigDecimal BigInteger] '[java.security MessageDigest])
(defn u [n] (UUID. 0 n))
(def asha :person.asha) (def ben :person.ben) (def zed :person.zed)
(def lane (ids/lane-id asha (u 1)))
(def sign-in {:who asha :verifier (u 40) :at 12})
(def her-act {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
              :based-on {(u 61) 41}
              :facts [{:e :note-17 :k :title :v "Groceries, Friday" :replaces (u 60)}]})
(defn sha [^String s] (let [d (.digest (MessageDigest/getInstance "SHA-256") (.getBytes s "UTF-8"))]
                        (subs (apply str (map #(format "%02x" (bit-and 0xff %)) d)) 0 12)))
(defn safely [f] (try (f) (catch Throwable t (str "THREW " (.getSimpleName (class t))))))
(defn stamped [x who] (assoc x :act-id (ids/act-id (:who x) (:lane x) (:pick x)) :door-time 1 :rules-edition 1 :base-point 0
                             :signed-in (assoc sign-in :who who)))
(defn line
  "What the tree does with one thing, sent by the party `who` signed in as."
  [thing who]
  (let [ready (safely #(additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in (assoc sign-in :who who)}))
        appended? (and (map? ready) (not (:could-not ready)))
        record (if appended? (:thing ready) (safely #(stamped thing who)))
        check (safely #(let [c (declaration/check record)] (if (contains? c :ok) :ok (:refuse c))))
        stray (safely #(declaration/stray-reason record))
        parsed (safely #(let [p (act/parse thing)] (if (contains? p :ok) :ok (:refuse p))))]
    (str "door=" (if appended? "appended" (pr-str (if (map? ready) (dissoc ready :appended) ready)))
         " digest=" (if appended? (subs (:digest ready) 0 12) "-")
         " stray=" (pr-str stray)
         " check=" (pr-str check)
         ;; taken: what a gate that tests for a stray first and then checks would take
         " taken=" (and (nil? stray) (= :ok check))
         " parse=" (pr-str parsed)
         " content=" (pr-str (safely #(some-> (digest/content-hex thing) (subs 0 12))))
         " text=" (safely #(sha (text/text thing)))
         " kind=" (pr-str (safely #(pacing/kind-of-act thing)))
         " room=" (pr-str (safely #(mapv (fn [[sent pace]] (pacing/room? thing sent pace))
                                         [[{:acts 1000000 :lanes-made 0} {:acts 0 :lanes-made 0}]
                                          [{:acts 3 :takes-away 64 :i-am-here 64} {:acts 1000}]
                                          [{:acts 3} {:acts 1000 :lanes-made 5}]
                                          [nil nil]]))))))
(def lines (atom []))
(defn case! ([label thing] (case! label thing (:who thing asha)))
  ([label thing who] (swap! lines conj (str label "\t" (line thing who)))))

;; ------------------------------------------------------------- written by hand
(def kinds
  {:given {:softland.store/given {:holder ben :covers [:part :notes] :see true :write true :give true :from (u 30)}}
   :lent {:softland.store/lent {:holder (ids/party :agent (ids/agent-id asha (u 7))) :covers [:part :notes] :see true :from (u 30)}}
   :exact {:softland.store/given {:holder ben :covers [:exact :notes (apply str (repeat 64 "a"))] :write true :from (u 30)}}
   :narrowing {:softland.store/narrowing {:of (u 31) :to {:covers [:part :notes] :see true}}}
   :ownership {:softland.store/ownership {:person ben}}
   :owner-state {:softland.store/owner-state {:seats [{:ownership (u 33) :person asha :weight 1}] :T 1 :counting :weights :signatures false
                                              :voice {:dies-with-state true :taken-back true :lent false} :stops-clock :any-taken-act-on-the-fixed-path}}
   :open {:softland.store/open {}}
   :voice {:softland.store/voice {:agrees-to (apply str (repeat 64 "b")) :under (u 34)}}
   :challenge {:softland.store/challenge {:against (u 33)}}
   :i-am-here {:softland.store/i-am-here {}}
   :setting {:softland.store/setting {:name :marked-keys :value #{:title}}}
   :limit {:softland.store/limit {:at-most 5}}
   :piece {:softland.store/piece {:piece :sign-in-way :value :google}}
   :hand {:softland.store/hand {:holder ben :piece :cap}}
   :key {:softland.store/key {:scheme :ed25519 :public (apply str (repeat 64 "a"))}}
   :leave {:softland.store/leave {}}
   :whose-agent {:softland.store/whose-agent {:agent (ids/party :agent (ids/agent-id asha (u 7))) :pick (u 7)}}
   :right {:softland.store/right-to-make-lanes {:holder asha}}})
(def place-of {:piece [:policy] :hand [:policy] :key [:person asha] :leave [:person asha] :whose-agent [:person asha] :right [:person asha]
               :ownership [:fixed-path] :owner-state [:fixed-path] :open [:fixed-path] :voice [:fixed-path] :challenge [:fixed-path] :i-am-here [:fixed-path]})
(defn of-kind [k] (let [p (get place-of k [:part :notes])]
                    (assoc her-act :place p :lane (if (#{:policy :person} (first p)) ids/base-lane lane) :facts [(get kinds k)])))
(case! "her act" her-act)
(doseq [k (sort (keys kinds))] (case! (str "one " (name k)) (of-kind k)))
(doseq [k (sort (keys kinds))] (case! (str "one " (name k) ", sent by Zed signed in as Zed, under Asha's :who") (of-kind k) zed))
(case! "her act, the sign-in names Zed" her-act zed)
(doseq [[label s] [["no sign-in" nil] ["a sign-in that is text" "asha"] ["a sign-in with no :who" {:verifier (u 40) :at 12}]
                   ["a sign-in whose verifier is :deploy" {:who asha :verifier :deploy :at 0}]
                   ["a sign-in whose verifier is :google" {:who asha :verifier :google :at 0}]
                   ["a sign-in of :system by :deploy" {:who :system :verifier :deploy :at 0}]
                   ["a sign-in with an email" {:who asha :verifier (u 40) :at 0 :email "a@b.c"}]]]
  (let [record (assoc her-act :act-id (ids/act-id asha lane (u 2)) :door-time 1 :rules-edition 1 :base-point 0)
        record (if (nil? s) record (assoc record :signed-in s))
        ready (safely #(additions/prepared her-act {:door-time 5 :base-point (fn [_] 1) :signed-in s}))]
    (swap! lines conj (str "her act on a depot with " label "\tdoor=" (pr-str (if (and (map? ready) (:could-not ready)) (dissoc ready :appended) :appended))
                           " stray=" (pr-str (declaration/stray-reason record))
                           " check=" (pr-str (let [c (declaration/check record)] (if (contains? c :ok) :ok (:refuse c))))))))
(doseq [[label f] [["a row with :v nil" #(assoc-in % [:facts 0 :v] nil)]
                   ["a row with :v nil and :is :hide" #(update-in % [:facts 0] assoc :v nil :is :hide)]
                   ["a row with :is :hide and no :v" #(update-in % [:facts 0] (fn [r] (-> r (dissoc :v) (assoc :is :hide))))]
                   ["a row with :v and :is" #(assoc-in % [:facts 0 :is] :inherit)]
                   [":based-on a text" #(assoc % :based-on "seen")]
                   [":based-on a keyword to a number" #(assoc % :based-on {:f 1})]
                   [":based-on an id to a vector" #(assoc % :based-on {(u 1) [1 2]})]
                   [":based-on an id to a negative" #(assoc % :based-on {(u 1) -1})]
                   [":based-on an id to 2^62" #(assoc % :based-on {(u 1) 4611686018427387904})]
                   [":based-on an id to 2^62 - 1" #(assoc % :based-on {(u 1) 4611686018427387903})]
                   [":based-on an id to a keyword of 300 letters" #(assoc % :based-on {(u 1) (keyword (apply str (repeat 300 "k")))})]
                   [":based-on left out" #(dissoc % :based-on)]
                   [":based-on nil" #(assoc % :based-on nil)]
                   ["a number of 256 bits" #(assoc-in % [:facts 0 :v] (.subtract (.shiftLeft BigInteger/ONE 256) BigInteger/ONE))]
                   ["a number of 257 bits" #(assoc-in % [:facts 0 :v] (.shiftLeft BigInteger/ONE 256))]
                   ["a number of 1,000 bits" #(assoc-in % [:facts 0 :v] (.shiftLeft BigInteger/ONE 999))]
                   ["a decimal of 300 bits" #(assoc-in % [:facts 0 :v] (BigDecimal. (.shiftLeft BigInteger/ONE 299) 5))]
                   ["a decimal of a 1 and 64 zeros" #(assoc-in % [:facts 0 :v] (BigDecimal. (.pow BigInteger/TEN 64)))]
                   ["a decimal of a 1 and 65 zeros" #(assoc-in % [:facts 0 :v] (BigDecimal. (.pow BigInteger/TEN 65)))]
                   ["a vector of 65,000 numbers" #(assoc-in % [:facts 0 :v] (vec (range 65000)))]
                   ["a vector of 70,000 numbers" #(assoc-in % [:facts 0 :v] (vec (range 70000)))]
                   ["a vector of 40,000 doubles" #(assoc-in % [:facts 0 :v] (mapv double (range 40000)))]
                   ["a string of 1,000,000 letters" #(assoc-in % [:facts 0 :v] (apply str (repeat 1000000 "x")))]
                   ["a string of 12,600,000 quotes" #(assoc-in % [:facts 0 :v] (apply str (repeat 12600000 "\"")))]
                   ["a string of 24,000,000 letters" #(assoc-in % [:facts 0 :v] (apply str (repeat 24000000 "x")))]
                   ["a vector of 900,000 doubles" #(assoc-in % [:facts 0 :v] (mapv double (range 900000)))]
                   ["a keyword with a slash and no namespace, in a value" #(assoc-in % [:facts 0 :v] (keyword nil "a/b"))]
                   ["a keyword with a space, in a value" #(assoc-in % [:facts 0 :v] (keyword "a b"))]
                   ["a keyword of 300 letters in a value" #(assoc-in % [:facts 0 :v] (keyword (apply str (repeat 300 "k"))))]
                   ["a marked key of 300 letters in a setting" #(assoc % :place [:fixed-path] :facts [{:softland.store/setting {:name :marked-keys :value #{(keyword (apply str (repeat 300 "k")))}}}])]
                   ["a marked key of 200 letters in a setting" #(assoc % :place [:fixed-path] :facts [{:softland.store/setting {:name :marked-keys :value #{(keyword (apply str (repeat 200 "k")))}}}])]
                   ["a key of small order" #(assoc % :lane ids/base-lane :place [:person asha] :facts [{:softland.store/key {:scheme :ed25519 :public (str "01" (apply str (repeat 62 "0")))}}])]
                   ["a key that names no point: ff…ff" #(assoc % :lane ids/base-lane :place [:person asha] :facts [{:softland.store/key {:scheme :ed25519 :public (apply str (repeat 64 "f"))}}])]
                   ["a taking away" #(assoc % :facts [] :ends [(u 5)] :based-on {})]
                   ["a taking away that carries :based-on" #(assoc % :facts [] :ends [(u 5)])]
                   ["a taking away of 400 ids" #(assoc % :facts [] :ends (mapv u (range 100 500)) :based-on {})]
                   ["an \"I am here\"" #(assoc % :place [:fixed-path] :facts [{:softland.store/i-am-here {}}] :based-on {})]
                   ["an \"I am here\" that holds a megabyte" #(assoc % :place [:fixed-path] :facts [{:softland.store/i-am-here {:note (apply str (repeat 1000000 "x"))}}] :based-on {})]
                   ["no act: :facts [] :ends [1]" (fn [_] {:facts [] :ends [1]})]
                   ["a making act" #(assoc % :place [:fixed-path] :facts [{:softland.store/open {}}])]
                   ["an unknown part" #(assoc % :wish 1)]
                   ["a symbol in a value" #(assoc-in % [:facts 0 :v] 'sym)]
                   ["a ratio in a value" #(assoc-in % [:facts 0 :v] 1/3)]
                   ["a list in a value" #(assoc-in % [:facts 0 :v] (list 1 2))]
                   ["NaN in a value" #(assoc-in % [:facts 0 :v] Double/NaN)]
                   ["a lone surrogate in a value" #(assoc-in % [:facts 0 :v] "a\ud834")]
                   ["bytes in a value" #(assoc-in % [:facts 0 :v] (byte-array [1 2 3]))]
                   ["the old list of fields" (fn [_] {:version 1 :who asha :lane lane :permission (u 3) :based-on {} :facts [{:e :n :k :t :v 1}]})]]]
  (case! label (f her-act)))

;; ------------------------------------------------------------- made by chance, from one seed
(def ^Random rnd (Random. 20261216))
(defn pick [xs] (nth xs (.nextInt rnd (count xs))))
(defn rand-string []
  (let [n (pick [0 1 3 8 40 70 200])]
    (apply str (repeatedly n #(pick ["a" "b" "s" " " "\"" "\\" "\n" "\t" "\r" "\f" "\b" "é" "任" "😀" "0" "\u0000" "\u007f" "\u0085" "'" "/" ":" "#"])))))
(defn rand-name [] (let [n (pick [1 2 5 30])] (apply str (repeatedly n #(pick ["a" "b" "Z" "-" "." "_" "?" "!" "*" "+" "=" "<" ">" "$" "%" "&" "1" "'" "#" "é" "任" "/" " " ":" "," "क" "्"])))))
(defn rand-big [] (let [bits (pick [1 30 63 64 65 100 255 256 257 300 1000 5000])
                        b (.setBit (BigInteger. (int bits) rnd) (dec bits))]
                    (if (.nextBoolean rnd) b (.negate b))))
(defn rand-decimal [] (let [b (rand-big) zeros (pick [0 0 1 3 7 8 9 16 63 64 65 70 200])
                            scale (pick [0 1 5 -5 30 -30 1000 -1000 2147483000 -2147483000])]
                        (BigDecimal. (.multiply b (.pow BigInteger/TEN (int zeros))) (int scale))))
(defn rand-double [] (pick [0.0 -0.0 1.0 -1.5 0.1 2.0E23 1.0E23 8.41E21 4.9E-324 Double/MAX_VALUE Double/MIN_NORMAL 1.0E-5 0.001 1.0E7 9.999999E6 1.0E21
                            123456.789 (/ 1.0 3) Double/NaN Double/POSITIVE_INFINITY (.nextDouble rnd) (* 1e300 (.nextDouble rnd)) (* 1e-300 (.nextDouble rnd))
                            (Double/longBitsToDouble (.nextLong rnd))]))
(defn rand-scalar []
  (case (int (.nextInt rnd 16))
    0 nil 1 (.nextBoolean rnd) 2 (rand-string) 3 (keyword (rand-name)) 4 (keyword (rand-name) (rand-name))
    5 (UUID. (.nextLong rnd) (.nextLong rnd)) 6 (.nextLong rnd) 7 (long (.nextInt rnd 100)) 8 (bigint (rand-big)) 9 (rand-big)
    10 (rand-double) 11 (rand-decimal) 12 (int (.nextInt rnd)) 13 (pick ['sym 1/3 \a (float 1.5) (short 3)])
    14 (rand-double) 15 (rand-decimal)))
(defn rand-value [depth]
  (if (or (zero? depth) (< (.nextInt rnd 10) 5))
    (rand-scalar)
    (let [n (.nextInt rnd 5) parts (fn [] (repeatedly n #(rand-value (dec depth))))]
      (case (int (.nextInt rnd 5))
        0 (vec (parts)) 1 (set (parts)) 2 (into {} (map vec) (partition 2 (concat (parts) (parts)))) 3 (apply list (parts))
        4 (into (sorted-map) (map (fn [v] [(keyword (str "k" (.nextInt rnd 9))) v])) (parts))))))
;; A collection made by chance can throw as it is built (a sorted map as a key beside a key it cannot
;; be compared with): such a draw is left out, the same in both runs.
(defn rand-value-safe [depth] (loop [] (let [v (try (let [v (rand-value depth)] (hash v) (pr-str v) v) (catch Throwable _ ::again))] (if (= ::again v) (recur) v))))
(dotimes [i 4000]
  (let [v (rand-value-safe 4)
        where (mod i 5)
        thing (case (int where)
                0 (assoc-in her-act [:facts 0 :v] v)
                1 (assoc her-act :based-on v)
                2 (assoc her-act :place [:fixed-path] :facts [{:softland.store/setting {:name (pick [:depot :builds-on :marked-keys :who-may-read-acts]) :value v}}])
                3 (assoc her-act :lane ids/base-lane :place [:policy] :facts [{:softland.store/piece {:piece (pick [:cap :longest-chain-of-lends :who-may-make-a-lane :pace-of-making-lanes :door-distances :sign-in-way]) :value v}}])
                4 (assoc her-act :based-on {(UUID. (.nextLong rnd) (.nextLong rnd)) v}))]
    (case! (str "chance " i " " (pick ["v" "v"]) where " " (sha (safely #(pr-str v)))) thing)))
;; one field of each kind replaced by a value made by chance
(dotimes [i 3000]
  (let [k (pick (vec (sort (keys kinds))))
        act (of-kind k)
        payload (val (first (get kinds k)))
        field (when (seq payload) (pick (vec (sort (keys payload)))))
        v (rand-value-safe 2)
        thing (if field (assoc-in act [:facts 0 (key (first (get kinds k))) field] v) (assoc-in act [:facts 0 (key (first (get kinds k)))] v))]
    (case! (str "chance-kind " i " " (name k) " " (pr-str field) " " (sha (safely #(pr-str v)))) thing)))
;; the faster paths: a decimal's strip and a keyword that reads back
(dotimes [i 4000]
  (let [d (rand-decimal)]
    (swap! lines conj (str "strip " i "\t" (safely #(let [s (act/stripped d)] (str (.unscaledValue s) " " (.scale s) " " (= s (.stripTrailingZeros d)))))))))
(dotimes [i 6000]
  (let [k (if (.nextBoolean rnd) (keyword (rand-name)) (keyword (rand-name) (rand-name)))]
    (swap! lines conj (str "keyword " i " " (sha (str (namespace k) "|" (name k))) "\t" (act/readable-keyword? k) " " (act/id-keyword? k)))))
(spit @(resolve 'user/out-file) (str (clojure.string/join "\n" @lines) "\n"))
(println "wrote" (count @lines) "lines to" @(resolve 'user/out-file))
(shutdown-agents)
```

```python
#!/usr/bin/env python3
"""RA2: the corpus's two outputs, 945f0dda and the tip, compared line by line."""
import re, collections, sys
S = "<scratch>"
old = open(S + "/out/r6-old.txt").read().rstrip("\n").split("\n")
new = open(S + "/out/r6-tip.txt").read().rstrip("\n").split("\n")
assert len(old) == len(new)
KEYS = ["door", "digest", "stray", "check", "taken", "parse", "content", "text", "kind", "room"]
def fields(line):
    label, _, rest = line.partition("\t")
    found = []
    for k in KEYS:
        m = re.search(r"(?:^| )" + k + "=", rest)
        if m: found.append((m.start(), m.end(), k))
    found.sort()
    d = {}
    for i, (s, e, k) in enumerate(found):
        d[k] = rest[e:(found[i + 1][0] if i + 1 < len(found) else len(rest))].strip()
    return label, d, rest
pairs = [(fields(o), fields(n)) for o, n in zip(old, new)]
print("lines:", len(old), "| the same on both trees:", sum(1 for o, n in zip(old, new) if o == n))
print("the faster paths: lines of 'strip' that differ:", sum(1 for o, n in zip(old, new) if o.startswith("strip ") and o != n),
      "of", sum(1 for o in old if o.startswith("strip ")),
      "| lines of 'keyword' that differ:", sum(1 for o, n in zip(old, new) if o.startswith("keyword ") and o != n),
      "of", sum(1 for o in old if o.startswith("keyword ")))
things = [((lo, do), (ln, dn)) for (lo, do, _), (ln, dn, _) in pairs if do]
print("things:", len(things), "| taken at 945f0dda:", sum(1 for (_, a), _ in things if a.get("taken") == "true"),
      "| taken at the tip:", sum(1 for _, (_, b) in things if b.get("taken") == "true"))
def show(title, pred, limit=12):
    rows = [(lo, a, b) for (lo, a), (_, b) in things if pred(a, b)]
    print("\n== " + title + ": " + str(len(rows)))
    c = collections.Counter(); first = {}
    for lo, a, b in rows:
        k = ("door " + a.get("door", "")[:58], "stray " + a.get("stray", ""), "check " + a.get("check", ""), "=>",
             "door " + b.get("door", "")[:58], "stray " + b.get("stray", ""), "check " + b.get("check", ""))
        c[k] += 1; first.setdefault(k, lo)
    for k, v in c.most_common(limit): print("  %5d  %s   e.g. %s" % (v, " | ".join(k), first[k][:64]))
show("WIDENED at the door: turned away at 945f0dda, appended at the tip", lambda a, b: a["door"] not in ("appended", ":appended") and b["door"] in ("appended", ":appended"))
show("WIDENED for a gate that tests for a stray and then checks: not taken at 945f0dda, taken at the tip", lambda a, b: a.get("taken") == "false" and b.get("taken") == "true")
show("WIDENED in the check alone: refused at 945f0dda, :ok at the tip", lambda a, b: a.get("check") != ":ok" and b.get("check") == ":ok")
show("WIDENED in the form alone (parse): refused at 945f0dda, :ok at the tip", lambda a, b: "parse" in a and a.get("parse") != ":ok" and b.get("parse") == ":ok")
show("WIDENED in the stray test: a stray at 945f0dda, none at the tip", lambda a, b: a.get("stray") != "nil" and b.get("stray") == "nil")
show("WIDENED in the pacing: no room at 945f0dda, room at the tip, under one of four windows",
     lambda a, b: "room" in a and any(x == "false" and y == "true" for x, y in zip(a["room"].strip("[]").split(), b["room"].strip("[]").split())))
show("MOVED: law 54's digest of a thing appended on both trees", lambda a, b: a["door"] == "appended" and b["door"] == "appended" and a["digest"] != b["digest"])
show("MOVED: the one text of a thing", lambda a, b: "text" in a and a.get("text") != b.get("text"))
show("MOVED: the content digest", lambda a, b: "content" in a and a.get("content") != b.get("content"), limit=4)
show("NARROWED: taken at 945f0dda, not at the tip", lambda a, b: a.get("taken") == "true" and b.get("taken") != "true")
kinds = collections.Counter((a.get("kind"), b.get("kind")) for (_, a), (_, b) in things if a.get("kind") != b.get("kind"))
print("\nthe pacing's kind moved:", dict(kinds))
```

</details>

<details><summary>r7.clj: the texts of collections whose parts are long and alike</summary>

```clojure
;; RA2: the texts of collections whose parts are long and alike, so that the comparison of two made
;; texts goes past their first 64 characters. Run on the tip and on the trial copy; the two outputs
;; must be the same, line for line. `(def out-file "...")` before the load names the file written.
(require '[softland.store.door.text :as text] '[softland.store.door.digest :as digest])
(import '[java.util Random] '[java.security MessageDigest])
(defn sha [^String s] (let [d (.digest (MessageDigest/getInstance "SHA-256") (.getBytes s "UTF-8"))]
                        (apply str (map #(format "%02x" (bit-and 0xff %)) d))))
(def ^Random rnd (Random. 77))
(defn pick [xs] (nth xs (.nextInt rnd (count xs))))
(defn long-string []
  (let [stem (apply str (repeat (pick [60 64 70 200 900]) (pick ["s" "é" "任" "😀" "\"" "\n"])))
        tail (pick ["" "a" "b" "é" "任" "😀" "😁" "0" "00" "~" " " "\""])
        cut (pick [0 0 0 1 5])]
    (str (subs stem 0 (max 0 (- (count stem) cut))) tail)))
(defn part [depth]
  (case (int (.nextInt rnd (if (pos? depth) 8 3)))
    0 (long-string) 1 (keyword (str (apply str (repeat (pick [70 300]) "k")) (.nextInt rnd 5))) 2 (.nextInt rnd 3)
    3 [(long-string)] 4 [(long-string) (part (dec depth))] 5 (into #{} (repeatedly (.nextInt rnd 4) #(part (dec depth))))
    6 (into {} (map (fn [_] [(part (dec depth)) (part (dec depth))])) (range (.nextInt rnd 3)))
    7 (list (long-string) (long-string))))
(def lines
  (vec (for [i (range 3000)]
         (let [n (pick [2 3 8 40])
               x (case (int (mod i 3))
                   0 (into #{} (repeatedly n #(part 3)))
                   1 (into {} (map (fn [_] [(part 3) (part 2)])) (range n))
                   2 {:v (into #{} (repeatedly n #(vector (long-string) (long-string))))})]
           (str i " " (sha (text/text x)) " " (digest/hex-of x))))))
(spit @(resolve 'user/out-file) (str (clojure.string/join "\n" lines) "\n"))
(println "wrote" (count lines) "lines; the SHA-256 of them all:" (sha (clojure.string/join "\n" lines)))
(shutdown-agents)
```

</details>

<details><summary>r10.clj: the edge of a ceiling</summary>

```clojure
;; RA2: the edge of a ceiling. The door walks her thing; the gate's check walks the record, which holds
;; the door's five stamps too. And how much text the bytes ceiling now leaves out. Run on both trees.
(require '[softland.store.door.additions :as additions]
         '[softland.store.door.ceilings :as ceilings]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.text :as text])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def base {:version 1 :who asha :lane (ids/lane-id asha (u 1)) :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(defn in-a-row [v] (assoc base :facts [{:e :n :k :t :v v}]))
(defn through [thing] (additions/prepared thing {:door-time 1797300000123 :base-point (fn [_] 4812) :signed-in {:who asha :verifier (u 40) :at 4790}}))
(defn said [ready] (if (:could-not ready) (dissoc ready :appended) :appended))
(defn gate [ready] (if (:could-not ready) :- (let [c (declaration/check (:thing ready))] (if (contains? c :ok) :ok (:refuse c)))))
(defn greatest-within
  "The greatest n from lo to hi for which the thing (make n) is within every ceiling, by halving."
  [make lo hi]
  (loop [lo lo hi hi] (if (>= lo hi) lo (let [mid (quot (+ lo hi 1) 2)] (if (nil? (ceilings/over (make mid))) (recur mid hi) (recur lo (dec mid)))))))
(println "the ceilings:" (pr-str (select-keys ceilings/ceilings [:parts :thing-bytes])))
(when (:parts ceilings/ceilings)
  (let [make (fn [n] (in-a-row (vec (repeat n 7))))
        n (greatest-within make 1 70000)]
    (doseq [k [n (- n 8) (- n 15) (- n 16)]]
      (let [ready (through (make k))]
        (println "a vector of" k "numbers (the most within the parts is" n "): door" (pr-str (said ready)) "| the gate's check of the record:" (pr-str (gate ready)))))))
(let [make (fn [n] (in-a-row (apply str (repeat n "b"))))
      n (greatest-within make 1 26000000)]
  (doseq [k [n (- n 150) (- n 300)]]
    (let [ready (through (make k))]
      (println "a string of" k "letters (the most within the bytes is" n "): door" (pr-str (said ready)) "| the gate's check of the record:" (pr-str (gate ready))
               "| bytes of the record's text:" (when-not (:could-not ready) (text/utf8-count (text/text (:thing ready))))))))
;; the bytes are counted as the text costs, or more: how much text a thing can hold and be turned away
(let [doubles (vec (repeat 65000 1.5))
      thing (fn [n] (assoc base :facts [{:e :n :k :t :v doubles} {:e :n :k :u :v (apply str (repeat n "b"))}]))
      n (greatest-within thing 1 26000000)
      over (thing (+ n 1000))]
  (println "65,000 doubles 1.5 and one string: the longest string within the ceiling has" n "letters; the thing's text is then"
           (text/utf8-count (text/text (thing n))) "bytes | one with 1,000 letters more: door" (pr-str (said (through over)))
           "| its text:" (text/utf8-count (text/text over)) "bytes, the ceiling" (:thing-bytes ceilings/ceilings)))
(shutdown-agents)
```

</details>

<details><summary>mutate.py: one change at a time, both proofs on each</summary>

```python
#!/usr/bin/env python3
"""RA2, N4: one small change to the bytes kept for good at a time, each on its own scratch copy of the
tip, then both proofs. Prints, for each change, each proof's count and the sentences that failed."""
import os, re, shutil, subprocess, sys, concurrent.futures as cf
S = "<scratch>"
TIP = S + "/tip"
D = "src-store/softland/store/"
M = [
 # name, file, old, new
 ("id: the first word softland/id/ -> softland/ID/ (the review's)", D+"door/ids.clj", '(str "softland/id/" word)', '(str "softland/ID/" word)'),
 ("digest: SHA-256 -> SHA-512/256 (the review's)", D+"door/digest.clj", '(MessageDigest/getInstance "SHA-256")', '(MessageDigest/getInstance "SHA-512/256")'),
 ("text: #uuid -> #id (the review's)", D+"door/text.clj", '(uuid? x) (str "#uuid \\"" x "\\"")', '(uuid? x) (str "#id \\"" x "\\"")'),
 ("id: its hash SHA-256 -> SHA-512/256", D+"door/ids.clj", '(MessageDigest/getInstance "SHA-256")', '(MessageDigest/getInstance "SHA-512/256")'),
 ("id: the colon after an input's count -> ;", D+"door/ids.clj", '(str " " (alength ^bytes b) ":")', '(str " " (alength ^bytes b) ";")'),
 ("id: the word run -> Run", D+"door/ids.clj", ':run   "run"', ':run   "Run"'),
 ("id: the word item -> Item", D+"door/ids.clj", ':item  "item"', ':item  "Item"'),
 ("id: the version nibble 8 -> 7", D+"door/ids.clj", '(bit-not 0xF000)) 0x8000)', '(bit-not 0xF000)) 0x7000)'),
 ("id: the second 16 bytes of the hash", D+"door/ids.clj", '(ByteBuffer/wrap hash 0 16)', '(ByteBuffer/wrap hash 16 16)'),
 ("id: a keyword input without its colon", D+"door/ids.clj", '(keyword? x) (str x)', '(keyword? x) (subs (str x) 1)'),
 ("party: the word run. -> Run.", D+"door/ids.clj", '{:agent "agent." :run "run."}', '{:agent "agent." :run "Run."}'),
 ("party: the word agent. -> Agent.", D+"door/ids.clj", '{:agent "agent." :run "run."}', '{:agent "Agent." :run "run."}'),
 ("the base's pick 0 -> 1", D+"door/ids.clj", '(UUID. 0 0))', '(UUID. 0 1))'),
 ("text: a BigInt's N -> n", D+"door/text.clj", '(str (.toBigInteger ^BigInt x) "N")', '(str (.toBigInteger ^BigInt x) "n")'),
 ("text: a BigInteger's N -> n", D+"door/text.clj", '(instance? BigInteger x) (str x "N")', '(instance? BigInteger x) (str x "n")'),
 ("text: a decimal's M -> m", D+"door/text.clj", '(str (act/stripped x) "M")', '(str (act/stripped x) "m")'),
 ("text: a decimal keeps its zeros", D+"door/text.clj", '(str (act/stripped x) "M")', '(str x "M")'),
 ("text: nil -> null", D+"door/text.clj", '(nil? x) "nil"', '(nil? x) "null"'),
 ("text: zero 0.0 -> 0", D+"door/text.clj", '(zero? d) "0.0"', '(zero? d) "0"'),
 ("text: a set at the top of a walk opens #< ", D+"door/text.clj", '(set? x) (do (take-text "#{")', '(set? x) (do (take-text "#<")'),
 ("text: a set at the top of a walk is not sorted", D+"door/text.clj", '(Arrays/sort sorted ^Comparator by-text)\n                       (push-texts! stack sorted "}")', '(push-texts! stack sorted "}")'),
 ("text: a map at the top of a walk is not sorted by its keys", D+"door/text.clj", '(Arrays/sort sorted ^Comparator by-key-text)', 'nil'),
 ("text: a vector inside a set or a key opens <", D+"door/text.clj", ':vector (made-text :seq "[" (.toArray done) "]" nil)', ':vector (made-text :seq "<" (.toArray done) "]" nil)'),
 ("text: a set inside a set or a key opens #<", D+"door/text.clj", '(made-text :set "#{" sorted "}" in-order))', '(made-text :set "#<" sorted "}" in-order))'),
 ("text: a set inside a set or a key is not sorted", D+"door/text.clj", '(Arrays/sort sorted ^Comparator by-text)\n           (made-text :set', '(made-text :set'),
 ("text: a map inside a set or a key opens <", D+"door/text.clj", '(made-text :map "{" parts "}" keys-in-order)', '(made-text :map "<" parts "}" keys-in-order)'),
 ("text: a map inside a set or a key is not sorted", D+"door/text.clj", '(Arrays/sort entries ^Comparator by-key-then-value-text)', 'nil'),
 ("text: the space between the parts of a long collection inside a set -> ,", D+"door/text.clj", '(== 1 (aget at 1)) (do (aset at 1 (int 0)) " ")', '(== 1 (aget at 1)) (do (aset at 1 (int 0)) ",")'),
 ("text: a list opens < (a list is no value)", D+"door/text.clj", ':else (do (take-text "(")', ':else (do (take-text "<")'),
 ("text: #other -> #Other (a class no gate takes)", D+"door/text.clj", ':else (str "#other " (.getName (class x)))', ':else (str "#Other " (.getName (class x)))'),
 ("text: #keyword -> #Keyword (a keyword that does not read back)", D+"door/text.clj", '(str "#keyword " ', '(str "#Keyword " '),
 ("text: #bytes -> #Bytes", D+"door/text.clj", '(take-text (str "#bytes " (alength ^bytes x) " "))', '(take-text (str "#Bytes " (alength ^bytes x) " "))'),
 ("text: NaN's text", D+"door/text.clj", '(Double/isNaN d) "#double \\"NaN\\""', '(Double/isNaN d) "#double \\"nan\\""'),
 ("text: a key and its value parted by two spaces, at the top of a walk", D+"door/text.clj", '(.add stack (value-of e))\n        (.add stack " ")', '(.add stack (value-of e))\n        (.add stack "  ")'),
 ("digest: her signature inside what was sent", D+"door/declaration.clj", '(conj stamp-parts :signature))', 'stamp-parts)'),
 ("content: without :version", D+"act.clj", '[:version :place :facts :ends])', '[:place :facts :ends])'),
 ("content: an own item's place counted from 1", D+"act.clj", '(map-indexed (fn [i id] [id i]))', '(map-indexed (fn [i id] [id (inc i)]))'),
 ("content: a row's key renamed too (:plain-key among the id leaves)", D+"act.clj", '#{:uuid :id})', '#{:uuid :id :plain-key})'),
 ("key: one y of order 8 off the list", D+"door/signature.clj", '         "26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05"\n', ''),
 ("form: :based-on up to 2^63 - 1", D+"act.clj", '[:int {:min 0 :below 4611686018427387904}]', '[:int {:min 0}]'),
 ("stamp: any keyword for the sign-in way", D+"door/declaration.clj", '[:verifier [:or :uuid [:enum :deploy]]]', '[:verifier [:or :uuid :word]]'),
 ("ceiling: :number-bits 256 -> 257", D+"door/ceilings.clj", ':number-bits    256', ':number-bits    257'),
 ("ceiling: :parts 65536 -> 65537", D+"door/ceilings.clj", ':parts          65536', ':parts          65537'),
 ("ceiling: :thing-bytes one more", D+"door/ceilings.clj", '(+ 18874368 (* 6 1024 1024))})', '(+ 18874369 (* 6 1024 1024))})'),
 ("ceiling: a double counts 23, not 24", D+"door/ceilings.clj", '(instance? Double x) 24', '(instance? Double x) 23'),
 ("pacing: free-bytes 8192 -> 8193", D+"door/pacing.clj", '  8192)', '  8193)'),
 ("pacing: 64 takings away -> 65", D+"door/pacing.clj", '{:takes-away 64', '{:takes-away 65'),
]
def one(i):
    name, path, old, new = M[i]
    d = f"{S}/mut/m{i:02d}"
    shutil.copytree(TIP, d, dirs_exist_ok=True)  # a copy that is there is written over, never removed
    p = os.path.join(d, path)
    s = open(p).read()
    n = s.count(old)
    if n != 1:
        return i, name, f"NOT APPLIED: the text occurs {n} times", []
    open(p, "w").write(s.replace(old, new))
    out = []
    for proof in ("act-proof", "door-proof"):
        r = subprocess.run(["clojure", "-M:store", "-m", "softland.store." + proof], cwd=d, capture_output=True, text=True, timeout=900)
        txt = r.stdout + r.stderr
        open(f"{d}/{proof}.txt", "w").write(txt)
        m = re.search(r"Checks: (\d+) passed, (\d+) failed, (\d+) errors", txt)
        failed = [l[7:150] for l in txt.split("\n") if l.startswith("FAILED")]
        out.append((proof, m.groups() if m else ("no count", r.returncode, txt[-300:]), failed))
    return i, name, "applied", out
if __name__ == "__main__":
    which = [int(a) for a in sys.argv[2:]] or range(len(M))
    workers = int(sys.argv[1]) if len(sys.argv) > 1 else 4
    with cf.ThreadPoolExecutor(workers) as ex:
        for i, name, status, out in ex.map(one, which):
            print(f"[{i:02d}] {name}: {status}")
            for proof, counts, failed in out:
                print(f"       {proof}: {counts}")
                for f in failed: print(f"           FAILED {f}")
            sys.stdout.flush()
```

</details>

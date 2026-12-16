# Door — the door's parts, and what arrives on a depot

[Parent: store](../README.md) · [Store source entry](../../../README.md).

The door is [door.clj](../door.clj), one folder up, beside [act.clj](../act.clj)
and [module.clj](../module.clj): the one piece of code by which a maker's act
goes into the store and its answer comes back. It is the only file of the door
that requires Rama. This folder holds what it stands on.

All of this folder is pure code and loads with Clojure alone.

The act's form is edition 1 made again (laws 5, 54, 57, 59; Sid's answers Q1,
Q2, Q8 to Q11, Q16, R1, R2), as `src/proposal/waist1-machine-2026-12-15/run-4/shapes.md`
gives it: nine fields that she sends, her signature beside them where
signatures are on, and five stamps of the door. [act.clj](../act.clj) declares
the nine; [declaration.clj](declaration.clj) the record as it arrives.

**What the door, the gates and her tool agree on.**

| File | Responsibility | State and lifetime |
|---|---|---|
| [ids.clj](ids.clj) | The ids that are hashes: an act's (sender, lane, pick), a lane's (maker, pick), an agent's and a run's (person, pick), an item's (act id, index). One function makes each, one says whether an id is made from given inputs. The base's id. | None. |
| [ceilings.clj](ceilings.clj) | The code's ceilings on one thing (law 49), and `over`, the one check of them, which the door calls first and the declaration calls first for a thing that reached a depot without a door. | None. |
| [declaration.clj](declaration.clj) | What arrives on a depot: the act's shapes and the door's five stamps and her signature, in `act.clj`'s language; the test for a stray; the check, which gives a stray's word first and then holds the ceilings, the shape, the rules, and the bytes of the texts of what an act starts. | None. |
| [text.clj](text.clj) | The one text of a thing: one function from anything to a string, the same in every process. | None. |
| [digest.clj](digest.clj) | Law 54's digest of what she sent, without the stamps and her signature; the content digest of what an act does, which a voice agrees to and a permission for one exact act covers; and the weight of a thing, counted in the walk of law 54's digest. | None. |
| [weight.clj](weight.clj) | What a part of a thing holds, in bytes, for a part whose one text does not say it. A walk with a stack of its own that stops at its bound. | None. |
| [signature.clj](signature.clj) | The check of a signature over law 54's digest against a key and its scheme, as fixed code; Ed25519 is edition 1's one scheme. The gate calls it, with the key that the base holds. | None. |

**The door's own pure parts.**

| File | Responsibility | State and lifetime |
|---|---|---|
| [additions.clj](additions.clj) | What the door does to one thing before the depot: the ceilings, the act id from her `:who`, `:lane` and `:pick`, the five stamps, and law 54's digest. It reads no clock and no record: the door hands it the time, the sign-in outcome and the function that gives the base point. The depot a lane starts with. | None. |
| [pacing.clj](pacing.clj) | A pure function for the door's pacing of one person: an act that only takes away and an "I am here" each have a number of their own, 64 in a window unless the pace gives one, which her other acts do not use up, and a thing is one of them only when it is small (8 KiB as the ceilings count) and holds nothing else; the making of lanes paced by the base's number. The door does not call it. | None. |
| [wait.clj](wait.clj) | The numbers of a maker's wait for an answer. | None. |
| [words.clj](words.clj) | Everything that the door says to a maker, as data: its own eleven words, the four answers, the two acks. | None. |

## How the files relate

[ids.clj](ids.clj) requires nothing of the store, so [act.clj](../act.clj) can
name the base's id. [text.clj](text.clj) requires the act, for what a value is.
[ceilings.clj](ceilings.clj) requires the act, the text and the weight.
[declaration.clj](declaration.clj) reads its shapes with the engine of
[act.clj](../act.clj) and holds the ceilings first. [digest.clj](digest.clj)
requires the declaration for the names of the parts that law 54's digest leaves
out, and the act for the content of an act. [additions.clj](additions.clj)
requires the ceilings, the declaration, the digest, the ids and the words.
[pacing.clj](pacing.clj) requires the act and the ceilings.
[door.clj](../door.clj) requires the additions, the wait and the words, and
nothing of the gates or the record.

## What arrives on a depot

```clojure
{;; hers, under law 54's digest
 :version 1 :who :person.3f2a… :lane #uuid "51c0…" :pick #uuid "c2d0…"
 :place [:part :notes] :stands-on [#uuid "9c11…"]
 :facts [{:e :note-17 :k :title :v "Groceries"}]
 ;; hers, beside it, where signatures are on
 :signature {:key #uuid "7a1e…" :bytes "…"}
 ;; the door's
 :act-id #uuid "8f1c…" :door-time 1797300000123
 :rules-edition 1 :base-point 4812
 :signed-in {:who :person.3f2a… :verifier #uuid "0b7d…" :at 4790}}
```

The door adds the five stamps and changes nothing she sent. The act id is the
one made from her `:who`, `:lane` and `:pick`, so her tool makes the same before
she sends, and a series has all its ids before its first act is sent. The base
point is what the function the door was opened with gives for the lane; brief H
gives the real one. The sign-in outcome is the runtime's and Auth's, stamped as
the caller gives it, in its form: who signed in, the id of the sign-in way, the
base point. No part can hold a token or an email.

## The order of a send

[additions.clj](additions.clj), then [door.clj](../door.clj):

1. The reading: a plain map, or `:read-the-act`.
2. The parts the door stamps: she holds none, or `:add-its-parts`.
3. The ceilings, before any walk whose cost grows with the thing, or
   `:fit-the-ceilings` with the ceiling's name. Nothing is appended and no
   digest is taken: what is turned away is not an act (law 49). The same
   walk turns away a thing that holds a keyword that does not read back as
   itself, `:read-the-act`: a depot could give it back as another.
4. The form of `:based-on`, a map from a 16-byte id to a whole number from 0
   to 2^62 - 1, or `:take-its-based-on` (law 39). No gate reads it and a depot
   keeps it for good, so the door appends no other.
5. The act id, from her `:who`, `:lane` and `:pick`, or `:make-an-act-id`.
6. The sign-in outcome's form, or `:stamp-the-sign-in`.
7. Law 54's digest, which reads the thing to its end, or `:read-the-act` for a
   thing that throws or whose text holds half of a surrogate pair alone.
8. The base point, from the opener's function, or `:stamp-the-base-point`.
9. In [door.clj](../door.clj): the read of the lane's depot, from the lane's
   own setting, or `:read-the-lanes-depot`; then one append, or
   `:append-cleanly`.

The door checks nothing of standing, and nothing of the act's form but
`:based-on`'s: an act that a gate will refuse is appended, and refused under
its own act id with the gate's word (12 October, entry 7).

## Boundaries

Nothing in this folder reads the record or calls Rama. Whether what an act
stands on is hers, what it lets her do, where each kind may sit, whether a
signature is needed and with which key, and whether a replaced row is current,
need rows of the record: those are the gate's. The door's calls of Rama's
client, its two clocks, and its waits are in [door.clj](../door.clj).

The door owns no state. It borrows four handles of Rama's client and the
opener's function for the base point, and holds one number, fixed at its
opening. It keeps nothing between two calls: a lane, an act id and a digest
that a maker kept read her answer through any door that is opened on the
module.

The door is not a check of the act, not sign-in, not a network edge, and not a
reader of facts for a screen. A frame's text is read before the door, by the
wire's reader; the ceilings do not reach it.

## Decisions this build stands on

Sid's decisions are in [the store source entry](../../../README.md), with his
reasons, and in `proofs/LAWS.md`, fifth pass. The door's:

| Decision | Where it shows |
|---|---|
| 13 October, entry 1: the clock comes before the depot, the door writes the time, no gate reads a clock | `door.clj` reads its server's clock once for a thing; `additions.clj` stamps it |
| 12 October, entry 7: an act from a sender who may not act is written to the log, and then refused | `additions.clj` reads no standing and no form |
| Law 5, Q8: five stamps before the depot | `additions.clj`, `declaration.clj` (`stamp-parts`) |
| Law 49: ceilings on one act; a flood turned away before the depot is not an act | `ceilings.clj` |
| Law 54, Q9, R2: the act id, an item's id, the digest of what she sent | `ids.clj`, `digest.clj` |
| Laws 55, 60, Q16, R1: a lane's id, an agent's id | `ids.clj` |
| Laws 29, 53, Q11, Q13: a cover of one exact act, a voice, by the content | `digest.clj` (`content-hex`) |
| Laws 32, 33, Q10: the signature beside the act; the scheme a value of the key | `signature.clj` |
| Laws 55, 58: room for what only takes away and for an "I am here", each under a number of its own; lanes paced by the policy | `pacing.clj` |

## A session's lines, Sid's to stop

Each is in `src/proposal/waist1-machine-2026-12-15/run-4/shapes.md`, the third
list at the top, or is this build's and is in its report
(`run-4/builds/A-report.md`):

- the kind of id is a word in its hash, and an id is written as a UUID of
  version 8, the first 16 bytes of SHA-256; the input that is hashed is in
  `ids.clj`;
- the base's id is the lane function of `:system` and the pick of all zeros;
- law 54's digest leaves out the signature and its key; the content digest is
  of `:version`, `:place`, `:facts` and `:ends`, and is 32 bytes;
- Ed25519 is edition 1's one scheme;
- the door's words, and the names of the stamps, the ceilings and their new
  numbers (`ceilings.clj`);
- the rules edition that the door stamps, 1 (`additions.clj`).

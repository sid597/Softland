# Run 4, stage 4: the arbiter's rulings

Two points, from `R4/arbiter-page.md` (written 23:41, 15 December 2026).
Frozen core `af839ec6`; laws: `proofs/LAWS.md` at its fifth pass. Read for
this: laws 16 to 21, 23 to 28, 53 to 55, 60, section K's lines on laws 21
and 43, section L's list after the third pass, and the tables of the second
to fifth passes. The page names no answer of Sid's, so
`R3/sitting-2-answers.md` and `R3/replies-after-run-3.md` were not opened:
Q4 and Q11 are read only as `LAWS.md` reports them.

| Point | Law | Ruling | Kind (rule 7) | Checked |
|---|---|---|---|---|
| 1. Neon's B8c | 21 | **the breaker is right** | core | in Lean |
| 2. The giver of an ownership | 26 | **the law does not settle it** (Sid's) | neither | what the core keeps: in Lean; the reading: by hand |

By kind: weak 0, core 1, Sid's 1. The writer right 0, the breaker right 1,
both wrong 0. Statements changed: none. Lines added to
`R4/next-edition.md`: 1 (point 1).

## 1. Law 21: a voice her agent sends does not stop her clock

**The breaker is right.**

- The rule is the head of the sentence: "Any taken act of hers on the fixed
  path stops the clock". What follows the colon lists such acts; it cannot
  add one that is not an act of hers.
- Law 53 gives the reason a voice stops it: "as a taken act of hers it still
  stops her clock (law 21)", and says what a voice is: "an act of its own, by
  one owner".
- What an agent sends is its own in the laws' words: "an agent's acts"
  (section K, law 43), "the party that acts under one id" (law 60). They go
  to its person only where a law says so (law 43's count). Law 21 does not.
- The head is the line that was stated to Sid (section K: "any taken act of
  hers on the fixed path … as P4 was stated to him (Q4)"); the second pass has
  it as "only her own fixed-path act stops the clock". "A voice of hers" is a
  session's wording (third pass, "A session's, inside the laws").

The mender's ground was the contrast of "a voice of hers" with "that she
sends". It does not hold: the same list has "an 'I am here'" with neither
phrase, and every entry takes "of hers" from the head. "Edition 2 read it
the same" says what the code did, not what the law asks.

**What shows it.** `proofs/.lake/scratch/arbiter/Arbiter.lean`, run with
`lake env lean`: exit 0, every guard holds, and the two `#eval` lines print
`(1, 2, true, false)` under `Table.v3` and under `Table.v5`. That is neon's
fixture with a control: owner 2 challenges owner 1 and her time has run out
at 20; agent 9's voice on the lend of her ownership is taken (a second entry
of `sent`, its `who` the agent), the clock is given `(.voice, .person 1)`,
and her time has no longer run out. Neon's own guard still fails at the
frozen core (`.lake/scratch/neon-read/BreakGuards.lean:309`). Not shown: the
state is hand-made (`vlLane`), not a reached line, and the taking back of a
voice is read from the definition (`Core.lean:2312`, tagged by the voice's
holder) and was not run.

**What the core must change** (the line is in `R4/next-edition.md`; nothing
is changed now): `fixedActsOf` (`Core.lean:2304`) and `answers`
(`Core.lean:1343`) read whose act it was from the item's holder; for a
voice, and for the taking back of a voice, they must read the act's sender.
An item keeps no sender today, so `answers`, which reads items, cannot tell
the two apart: that is part of the mend.

One note beside the ruling, not part of it. Law 17 keeps "what stops a
challenged owner's clock (law 21)" as a value of the owner state, so whether
a lent voice should stop it is the owners' to set. The core files a lent
voice under her own `voice`, so `stops` cannot say either answer on its own.
Law 21 gives the default: the acts she sends.

**Is a statement weak by saying the mender's reading?** No (by hand:
`grep voiceLent` over `Machine/Laws` and `Machine/LawsPairs`).
`herAnswerStopsHerClock` (`Laws/D_Owners.lean:468`) is said only where
`os.voiceLent = false` and of an act she sends, where the two readings
agree. The pairs' one owner state with `voiceLent := true` (`osM`,
`LawsPairs/D_Owners.lean:446`) is used for the making of a lane, not for
the clock. So nothing was edited; the page names no statement of D.

Left for the runner: the cell where voices can be lent is said by no
statement (there too her own act stops her clock, and a voice she does not
send does not). A statement of it is false at the frozen core, by the file
above. Whether the hypothesis `os.voiceLent = false` is needed for the half
that is said was not checked.

## 2. Law 26: who gave an ownership, and what from

**The law does not settle it. It is Sid's.**

- Law 26: "Every permission, an ownership among them, has its own id (made as
  law 54 says), and keeps the name of who gave it and the id of the
  permission it was given from".
- The id is settled and is stated: law 17 names an ownership "by its id (law
  26)", and `Laws/B_Judging.lean:179` says of every start that it is kept
  under `itemId a.id k`.
- No law says who gives an ownership or what permission it is given from. It
  comes by the making of a lane (law 55), from "whoever deploys" (law 23), or
  by an owner act on voices that reach T (law 17). Law 24's "a permission
  comes only from someone who holds it" fits none of the three.
- Nothing else in the laws reads the value: "An ownership is ended only by an
  owner act" (law 28), so a giver has no power over it.

**The open choice, in one line:** what an ownership keeps as "who gave it"
and "the permission it was given from": the sender of the act that started
it, the owners whose voices let that act through, or nothing (the words "an
ownership among them" reaching the id alone); and what the first ownership
of a lane and of the base keeps.

**The statement pins neither side, and stays as it is.**
`aPermissionKeepsWhoGaveItAndWhatFrom` (`Laws/E_Permissions.lean:213`) says
it of a give, a lend, a release and a hand. It is not weak: what it leaves
out is what the law leaves open. Its docstring still says the reading is
"left to the arbiter"; it is now left to Sid. That one phrase was not edited,
so that E's proofs are not built again for a comment: it can change with the
file's next edit.

**The core:** no fault ruled, and no line in `R4/next-edition.md`. It keeps
`giver`, `givenFrom` and `lentFrom` as `none` for an ownership
(`Core.lean:2325`; `isPermission .ownership = false`): checked in Lean, the
last two guards of `proofs/.lake/scratch/arbiter/Arbiter.lean`. That is what
exists, not a reading of the law. If Sid's answer is the first or the second
choice, the core changes in the next edition; if the third, law 26's
sentence does.

For the ledger (the runner adds the row): law 26; the open choice above; the
statement and the core as they stand.

## Assumed, not checked

- Point 1 at a reached line under `Table.v5`: the scratch runs the gate of
  `Table.v5` from a hand-made state. No history from a deploy was built.
- "One person and her agents reach it" for point 1: not checked. By law 21 a
  challenge is another owner's; the history has owners 1 and 2.
- A scratch Lean file is not among the files this brief lists; it was
  written under `proofs/.lake/scratch/arbiter/`, where `COMMON.md` puts
  scratch Lean.

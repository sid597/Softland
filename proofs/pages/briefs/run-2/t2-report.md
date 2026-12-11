# Report t2 — the maths side: five forms mended, M1 d4 held to the theory

RUN 2, 11 December 2026. `lake build Softland.Theory` passes. New:
`pages/joint-check-m1.md`. Changed: `pages/4-forms.md`, `pages/5-map.md`.
Findings X133 to X142 are at the end of `pages/findings/m1-breaks.md`.

**The five.** X128 `CanAddToOwn`: leaves out what the software decides by in
G and, as before, in her own layer (turned by a hair: both; a setting in her
own layer has a range). X129 `CanRestOnAnother`: the two differ. X127
`CanStayOrFollow`: a point of G's line at which G said what it says now.
X126 `RoadStaysShown`: a heard ask is shown, ever after, to its sender and to
whoever then answers; a heard act that names an ask, to that ask's sender.
`AskIsShown`, `AnswerIsShown`, `ShownOnlyIfHers` agree with d4 and stand.
X125 `CannotTell`: **position turned.** Causal ways on and the verdict rule
are in, and are not enough: on d4, "p1 lets an agent answer; it replies"
against "it replies" (refused) tells the asker apart. Added: the two ways on
tell her alike (`ToldTo`, `ToldAlike`: each ask on that line, and each act
that names an ask of hers, is heard in both or in neither; X133). And
`Causal` now counts the acts that the first start brought (X134).

**Break, or cannot hold together, on d4** (each replayed once on the
builder's Lean of 11:45; the other 69 and both of `Deploy` stand by argument):
- `LentNeverEndsItsSource` breaks: an agent ends a "may" of its own, and what it gave a party it borrows from falls. The builder's run found it too. Design (X138).
- `TiesBackToAPerson` breaks: G's one holder was given the seeing of G by an agent, which sees G "from G's holders". Five acts. Design (X139).
- `JudgedAtItsPoint` breaks: two states with the same lines, a give heard in one and refused in the other; an end is judged differently. The sentence (X140; its mend compiles, not put in).
- X125's form as proposed, with `ReplyNamesItsAsk` and `AnswerIsShown`: holds only in a design that shows refused replies. Mended (X133).
- `CanReplyWhileAnswered`, `NeedsCodeNamesARequest`, `NoChainRevisits`: for an ask that has been through K, they hold only by naming a refused request (X141).

**What I would change in d4.** Rule 4 counts every "may" that falls with the
one it ends. One who is let in has what she was given there ended, and a
given "may" also falls with its giver's right to give. A stay and a bring-up
reach a first place only: say the two-act way, or give acts ids and refuse a
second sending (X137). Nine loose places: joint-check-m1.md, section 3.

**Stale checks.** M0: `M0/Design.lean`, `empty_roadStaysShown` no longer
compiles, so `lake build` of the whole tree fails there. The proof that
replaces it, tested on a copy: `constructor`, then
`· intro _ _ _ _ L h; cases h`, then `· intro _ _ _ _ _ q h; exact h.elim`.
`M0/Forms.lean`: `canStayOrFollow`, `canAddToOwn`, `canRestOnAnother`. M1:
the builder has restated the five; each stands or is empty in its run of
11:45. Its `NothingExposed` splits a history only at its first hidden act
(it cannot reach X133's history); its `JudgedAtItsPoint` compares whole
layers (it cannot find X140).

**Not sure of.** `NothingExposed` on d4: argued, the likeliest place for a
fourth break. `NothingByName` on states that no history reaches.
`SameInAnyOrder` with an act twice in a history. `TiesBackToAPerson` with
only half of X139's change. For the proofs: 13 invariants in order, and two
relations between two runs, in joint-check-m1.md, section 4.

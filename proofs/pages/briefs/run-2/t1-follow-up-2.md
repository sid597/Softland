# Brief — run 2, the maths side, a third ask: what the blind read-backs found in the theory

For the subagent that made the forms of run 2. Your work so far is committed
(`a210f742`, `68c9565d`). Paths are from the repository root. The rules of
your first brief still hold.

Two fresh readers wrote the forms page and the Lean (without comments) back
in plain words, and a third set their words beside the statements and the
forms: `proofs/pages/read-back/run-2/forms.md`, `lean.md`, and
`differences.md` (161 entries, listed generously; it is 1,100 lines, so open
only the entries named below, by their heading). The orchestrator judged the
list. What follows is what has to change. Everything else on that page is
either known (a finding names it) or a bound that a design may be stricter
than, and stays.

## A. No design can hold `Holds` as written

`HoldersCanEnd` has no condition that someone holds the layer. For a layer
nobody holds, "its holders, alone" is the empty history, so the sentence says
that nobody may change or give anything there. Then nobody can start a
layer: `CanMakeALayer` asks that a person comes to hold one, `HolderMayAll`
gives her every deed, and `GivenByAHolder` asks that she had it before.
Checked against the Lean by the orchestrator; it is right. Your joint check
called the smallest design sound, and it is not, for this reason.

- Mend `HoldersCanEnd`: for a layer that someone holds.
- `CanStayOrFollow` has the same gap (as written it forces every layer that
  rests on G and is not closed to have a holder). Mend it the same way.
- `ReadIsNearestFirst`: for a layer nobody holds its condition is empty and
  the read is forced to take everything beneath. Say it for a layer that
  someone holds.
- Then look once at every sentence in which "the holders" or "those who
  answer" act alone, or a condition ranges over holders, for the case where
  there are none.

## B. "It takes the number" is broken by the last voice

`FewerCannotEnd` and `OneAloneCannot` say "never alone" from every state
reached. Take any design in which `EnoughCanEnd` is not empty: as many
holders as the number end a third one's holding, by a history of their own
acts. Each act has one sender. Look at the state just before the act that
ends the holding: it is a state reached, the third still holds, and one
party, alone, with one act, ends her. So both "never alone" sentences fail
there. The sentences can all hold only in a design where no layer ever has
more holders than its number, which is an empty truth. The same bites for
closing: where every holder but one has joined, the last one closes the
layer alone.

What the product means is that it takes so many voices, and a voice already
given counts. Say that exactly:

- An act after which a party no longer holds a layer that she held, and that
  she did not send herself: as many holders as the number (or all of the
  others, when they are fewer) have each sent an act on that layer's line
  that says so, and each of them still held the layer when the last one
  acted. The same for an act after which a party holds a layer that had
  holders (X103), for an act that lowers the number, and for the act after
  which a layer is closed for good (every holder, or as many as the number:
  say which the form asks, and why).
- A design will have to answer which acts say such a thing, as `closes`
  does for closing. Add what `Design` needs, at the end.
- "One alone cannot" (S73) should still be said in a way that a history
  shows: from a state where no other holder has said so, one holder, with
  any parties that do not hold the layer, never ends another's holding or
  closes the layer. If that follows from the sentences above, prove it or
  say why it does; if it needs its own sentence, give it.
- Whether a voice can be taken back, and what happens to a voice when its
  holder is ended meanwhile, are the design's: say what the sentences leave
  open.
- Bring `joint-check.md` up to date: the forced list, the pull "S44 · S73 ·
  S72", the smallest design, and how these are proved. Your claim there that
  the two "never alone" sentences are proved "by induction with a stronger
  claim" does not stand for a design that gathers voices over acts.

## C. Smaller things in the Lean

- `SameInAnyOrder`: `Alike` does not compare `judgedAt`, so the docstring's
  "which point judged an act can be read off the lines" does not follow.
- `OwnIsOnesOwn`: nothing keeps a party's own layer from being G or K.
- `NeedsCodeNamesARequest`: the ask to K that the reply names need not be
  about the ask replied to. If it should name that ask (the walk W9 has
  it so), say so.
- `SeesSame` compares the reads from her own layer only. A person may hold
  further layers; a read from each of them is hers to make.
- `DifferOnlyAt`, `ReallyDecidesBy`, `DecidesAtThePoint`: "differ only in
  what G says there" leaves reads, lends, whom a "may" came from, who is
  shown what and the points free, so the two states may differ in more, and
  the verdict could turn on that. Tighten as far as two states reached can
  be alike, or say on the forms page exactly what may differ.

## D. Wordings on the forms page that the reader could not read

- S46: "every third party reads what she read" was read as "what the trying
  party read". The Lean says each third party reads what it read before.
- S25: the reader took acts on G's line to move every layer's point. Say
  plainly that a layer's point is moved only by an act on that layer's own
  line, also when a holder of G brings it up.
- S30: "each link still having it" was read two ways.
- S20, S53: "down", "up" and "passed down" are used and not fixed.

## What does not change

Do not add a question for the verdict that an act on a line got (X115, the
third part of X101): it is noted as a limit, and a later run may take it.
Do not touch a sentence that is not named above unless A's last bullet finds
it.

## Findings

Add to `proofs/pages/findings/run-2.md`: one finding for A and one for B
(what was wrong, how it was found: the blind reader of the Lean for A; the
orchestrator, from that reader's line on `OneAloneCannot`, for B), and a line
under any earlier finding that this ask changes. Each as before.

## Size and cost

The estimate given to Sid is 0.15 to 0.3 million tokens. B is the part that
needs thought; A, C and D are small.

## Done when

`lake build Softland.Theory` passes from `proofs/`; `stale.py` reports no
stale mention; `4-forms.md`, `joint-check.md` and `findings/run-2.md` are
brought up to date.

## Your last message

At most 20 lines: each change to `Design`, one line each, with what an empty
design answers and what the smallest design answers; each sentence added,
changed or removed, by name, one line each; whether "one alone cannot" now
follows or stands by itself; what the new sentences leave to a design; and
whether, held again to the smallest design in your head, any other sentence
now fails.

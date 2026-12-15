# After run 3: his replies

Given by Sid on 15 December 2026, the evening run 3 ended, to the two rows
that [MORNING.md](MORNING.md) left for him (K253 with K315, and K283 of the
[ledger](ledger.md)) and to two smaller things on that page. There was no
packet and no sitting: the rows were on the page with the roads the ledger
names. Run 4 reads this file.

## His words

He typed "my replies they are" and pasted the text below under it. A line
typed outside a paste that says the paste is his makes it his. It was not
yet in the record when this was written.

> Locked my two Run-3 decisions (plus cleanup):
>
> 1. K253 = A (agent-instance ID): An agent instance's ID is a 16-byte hash of
>    (person, pick), matching act and lane IDs (law 54). One person per agent
>    instance is fixed by construction (no squatting); shared agent blueprints
>    stay ordinary data in Softland; cross-person service agents belong to their
>    creator person and others can still lend to them when allowed by law 24.
>
> 2. K283 = Yes (opaque item IDs): Every started item's ID (permission, hold,
>    voice, etc.) is derived as an opaque 16-byte hash of (act-id, index) — NOT
>    a raw [act-id, index] pair — closing hidden-item probing leaks and keeping
>    retries deterministic. Refusals for "not yours" and "not found" stay
>    indistinguishable.
>
> 3. Also ok to apply K250 (law 3 wording matching Q5/law 60) and delete the
>    empty stray file `proofs/Machine/LawsPairs/S_DualSilence.lean.new`.

## R1. Whose agent an agent is (K253, K315)

**The agent's id is made from her.** An agent's id is one 16-byte hash of
its person and a value she picks, as an act's id and a lane's id are made
(law 54). Of the three roads the ledger names (the agent confirms; the id is
made from her; the first record stands) this is the second.

What his words settle:

- One person per agent, by how the id is made. Nobody can record another
  person's agent as hers, and nobody can take an id before her.
- What several agents are made from (a shared blueprint) is ordinary data in
  Softland. It is not a party and has no person.
- An agent that serves several persons is its maker's. Others lend to it as
  to someone else's agent, where law 24 lets them.

A session's lines, his to stop:

- **What the second claim gets** (the other half of K253, and K315): it is
  refused. A hash does not show its person, so the base still keeps the
  fact "this agent is hers" (law 60), and the gate checks the id against the
  person who records it, with her pick beside it, as it checks the sender's
  half of an act's id. A record under an id not made from its sender is
  refused. This is how "fixed by construction" holds, and it is the mend of
  K313, which no longer waits.
- "Agent" in the laws is his "agent instance": the party that acts under
  one id.

## R2. An item's id (K283)

**Yes.** Each item an act starts (a permission, a hold, a voice and the
like) gets an id that is one opaque 16-byte hash of the act's id and the
item's index in the act. The pair is never written as the id. The same act
sent again gives the same ids. An act that names an item that is not hers
is refused in the same words as one that names an item that is not there.

A session's line, for the core's next edition and its statements:

- The two sentences do different work. The hash makes an id say nothing of
  its act or its place. It does not by itself make an id impossible to
  guess: an act's id is a hash of the sender, the lane and her pick, and a
  pick that counts 1, 2, 3 can be tried by anyone who knows her and the
  lane. What closes the leak is the second sentence: a guessed id gets the
  same refusal whether the item is there or not. So the core's mend needs
  both, and the non-interference statements rest on the refusal being the
  same, not on ids being hard to guess.

## R3. Law 3's wording, and the stray file

- K250: law 3 now names the base's record of whose agent an agent is.
- The empty file `proofs/Machine/LawsPairs/S_DualSilence.lean.new` (0
  bytes, never committed) was deleted on his word.

## Where it landed

- `proofs/LAWS.md`, fifth pass: laws 3, 26, 54, 59 and 60. No law added.
- `ledger.md`: rows K250, K253, K283, K313 and K315 say how each was
  answered.
- `next-edition.md`: the two lines that waited on him carry his answer.
- Not in `proofs/MACHINE.md` or the Lean core, which is edition 2, frozen at
  `d7a609cc`: ids there are plain numbers, and the policy can hold two
  persons for one agent. Both are the core's next edition's.

## For brief A, which writes the bytes

A session's note, not his: four ids are now hashes (an act's, a lane's, an
agent's, an item's), and a lane's and an agent's take the same two inputs.
If the hash also takes the kind of id, an id of one kind is never an id of
another. The exact bytes are brief A's (law 54).

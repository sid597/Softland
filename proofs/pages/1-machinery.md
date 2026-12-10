# 1 Machinery — what is inside this work

Drafted by RUN 1 on 10 December 2026. The paragraph is a session's wording.
Sid accepted it as drafted on 11 December (D3, ‹bd689ca6›: "yes to the rest",
of packet A's line "the paragraph of the machinery and the ten walks, as
drafted"). Only his word changes it ([WORK.md](../WORK.md)). His words that
it rests on are under it, each with its record id; all are in
[sources.md](sources.md), copied from the record.

## The paragraph

The machinery is a short stack of layers and the traffic between them. At the
bottom, outside Softland, is the codebase: Clojure that is deployed. On it
stands the base, the first layer inside Softland: the shared ground of tools
and defaults, kept as data and maintained by a few people and agents. On the
base stands one user's own layer ("sid"), and beside it the layers of N users
like him. Inside the machinery are: who holds each layer and who may do what
in it, which is said by permissions that are themselves inside; what each
layer knows of itself; building on top of a layer; and a road in both
directions, on which a need goes down from the layer that has it to the layer
it builds on, and replies and changes come back up. Where a need cannot be
met inside, the road ends at the codebase as a request for new Clojure. The
base can be added to from inside, and stays stable as it is added to.

## His words that it rests on

- "we are taking a smaller closed YET complex machinery that should be able to
  do the work we assign now and in the bigger visions." (‹6b504219›, 10 Dec)
- "I described one example of process that I would like to have on codebase,
  first softland layer: the base and the next "sid" layer, N similar users.
  And how there is division of work, permissions, knowing their own layer,
  building on top etc. grab all from the prompts i alredy gave you."
  (‹6b504219›)
- "Softland has (or will have) a shared ground that everyone stands on: the
  ingestors, converters, tools, sign-in ways and defaults that come with it.
  Most of Softland is meant to be that ground, kept as data. A few people and
  agents maintain it, and everyone else builds on it." (‹b8efca83›, 10 Dec; a
  session wrote the paragraph on 9 December in «bf00dcdc», he added "(or will
  have)" and went on: "This is a product statement that needs to be true for
  softland")
- "there are 3 work-layers": User Sid, User System, Outside Softland Repo
  (his handwritten pages, ‹253a8749›, 10 Dec;
  [transcribed](sids-notes-2026-12-10.md))
- "So its like bidirectional communication that should be possible what I
  described above is how it will flow from top down the dependency tree but
  the replies and changes and all that should flow back up as well." (his
  pages)
- "now it is turning out that there is no way to add anything that is not
  already done on the firs deployment no way to extend the base system"
  (‹b8efca83›)
- "how will be make the system more stable as it evolves: under the :system
  user or owner of :base lane" (‹b8efca83›)

## What the last sentence adds

"The base can be added to from inside, and stays stable as it is added to" is
in no line of his as a sentence. He says the first half as a lack ("no way to
extend the base system") and the second half as a question with its answer
("how will be make the system more stable as it evolves"). That both must hold
together was the session's reading, and it was the point where the draft
statements contradicted ([findings](findings/contradictions.md), X1). He has
since said what each half means: A1 and A7 of packet A (D2), which are S11
and S9 in [3-statements.md](3-statements.md).

## "Layer" on these pages

"Layer" here is his word as his pages use it: a work-layer, such as "User
Sid", "User System", "Outside Softland Repo". A layer is a body of work that
someone holds and can answer for. It is not the store's "lane" (what one gate
puts in order). A layer may turn out to be one lane, several, or a part of
one; his pages say "(lane, group)". No statement on these pages says which.

## Inside this work

- The parties: a person, an agent that acts for a person, the name the
  software writes under, whoever deploys.
- The layers, who holds each, and what builds on what.
- Things kept as data in a layer (a tool's code, its data, a default, a
  sign-in way, a permission), and who may add, change, retire, read, lend,
  adopt, try and undo them.
- The road of asks and replies between layers.
- The line between inside and the codebase: a deploy as an act from outside.

## Outside this work

- "the biggest vision of what softland should be able to do. But for this
  work we are not thinking about that." (‹6b504219›)
- How a tool that is data is run.
- Pages, the renderer, and how a person's act is sent from a screen.
- How sign-in establishes who someone is. It enters as an assumption: a
  sender is who the act says.
- Speed, storage, and the numbers of limits.

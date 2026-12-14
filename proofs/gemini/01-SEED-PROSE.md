# 01 — Seed Product Prose (Immutable Input)

rev: 1

This file holds the closed product machinery to formalize and verify. Section A
contains Sid's own statements verbatim (from the 9–10 December 2026 exploration
prompts and his handwritten notebook pages `(2)` and `(3)`). Section B contains
four explicit scope seeds added during loop planning; Section B items are
session-proposed defaults that Sid may turn, never written as Sid's own words.

Out of scope for this work: Softland's broader spatial UI, renderer, trails, and
domain-specific applications — except that no Floor choice here may paint the
broader medium into a corner.

---

## Section A — Sid's Verbatim Product Statements (`LOCKED-SID`)

### A1. Shared Ground, Players, and Post-Deployment Extensibility (Prompt 1)

> Softland has (or will have) a shared ground that everyone stands on: the
> ingestors, converters, tools, sign-in ways and defaults that come with it.
> Most of Softland is meant to be that ground, kept as data. A few people and
> agents maintain it, and everyone else builds on it.
>
> This is a product statement that needs to be true for softland, now notice
> that we have different players at hand that makes this a complex topic to
> think from correctness of behaviour as we want from Softland.
>
> we have:
> - what do we build in softland: anything
> - where do we store the tools code and then whatever the data needed produced
>   by those tools: code as data
> - who is going to make that: users
> - what can the users do in the system, how and where we define them:
>   permissions/access-control
> - but since everything is going to be in softland and code as data how will we
>   make the system more stable as it evolves: under the `:system` user or owner
>   of `:base` lane
>
> and much more
>
> now it is turning out that there is no way to add anything that is not already
> done on the first deployment no way to extend the base system [...]

### A2. Cross-Layer Communication Protocol & The Three Work-Layers (Notebook Pages `10/12/26` `(2)` & `(3)`)

Transcription of handwritten page `(2)`:

> - sort of equivalent of rfc or git or protocol for communication between
>   different (lane, group)
> - what am I thinking through here?
>   when I start inhabiting softland and want to communicate inside it how will
>   it happen
>   there are 3 work-layers e.g.
>   - **User Sid** $\to$ I want to import pdf into the system is there code that
>     I can reuse or do I have to build it myself, if myself what am I building
>     on top of.
>     All this should be answerable by system like which of these question are
>     answerable by the system which are not. Having only this much will give
>     clarity and signal to both sid and system.
>   - **User System** $\to$ I got request for these question, I should reply
>     both the what can system tell & the specific of these answers (which will
>     be a combo of, see this query, pstate, or guide for xyz etc.) the system
>     will point to the hows and will for itself note down what it can answer,
>     what it should build inside and what genuinely requires new code
>     deployment in clojure.

Transcription of handwritten page `(3)`:

>   - **Outside Softland Repo:**
>     Get requests or reports of how the system is running and requires more
>     code to be deployed as clojure because something is not possible in
>     existing softland.
>
> - - - -
> So its like bidirectional communication that should be possible what I
> described above is how it will flow from top down the dependency tree but the
> replies and changes and all that should flow back up as well. E.g for the
> replies like "watch this pstate" thats it but for anything that the layer
> thats being asked to reply doesnt have it then needs equivalent to bug
> reports, feature requests, discussion etc. basically a way for agents to hold
> and tell the usecase, receiving agent hold their layer and replying, able to
> communicate in a way that is to the point but also auditable etc.

### A3. Scope of Closed Machinery & Avoidance of Stale Decisions (Prompts 3 & 4)

> - first we have the biggest vision of what softland should be able to do. But
>   for this work we are not thinking about that.
> - we are taking a smaller closed YET complex machinery that should be able to
>   do the work we assign now and in the bigger visions.
> - I described one example of process that I would like to have on codebase,
>   first softland layer: the base and the next "sid" layer, N similar users.
>   And how there is division of work, permissions, knowing their own layer,
>   building on top etc.
> - [...] if something is added here that i think is old decisions that need not
>   be carried and they are then it will lead to proof that is correct from
>   mathematical pov but not the product pov.

---

## Section B — Explicit Scope Seeds Added in Planning (`SEED-PROPOSED`)

These four seeds make explicit what is required so the mathematical model tests
real adversarial, multi-hop, I/O, and reactive conditions rather than only
2-level cooperative happy paths:

- **S1 · Adversarial & Faulty Threat Model Among Users, Agents, and Stored Code:**
  Any of the $N$ users, their delegated agents, or shared/community code-as-data
  tools may be buggy, greedy, or actively hostile — attempting to read or
  exfiltrate private layers, corrupt or spam `:base` or shared inboxes, spoof
  asks/replies, swap reviewed drafts before promotion (TOCTOU), escalate
  permissions, or lock maintainers out of sign-in / `:base` maintenance.
- **S2 · Arbitrary $K$-Deep Dependency DAG (Not Hardcoded Two Levels):**
  Layers above `:base` are not restricted to a flat star: a user or group layer
  can build on one or more intermediate group/library layers that in turn build
  on `:base` ($K$ hops deep, including potential cycles if independent layer
  owners update dependencies concurrently). The exact same self-knowledge,
  downward ask, triage, upward watch/reply, local override, and promotion
  protocol must compose uniformly across every dependency edge.
- **S3 · Pure In-Land Transforms vs. External-World I/O & Compute Boundary:**
  Some tools are pure transformations over stored data, whereas ingestors (e.g.,
  files/PDFs/network) and sign-in ways (e.g., external identity providers)
  interact with the outside physical world (external bytes, secrets, network
  verification, heavy external compute). The formal model must represent both
  pure data evaluation and gated external-effect capabilities so the boundary
  between `:base` data and `Outside Softland Repo` floor deployments is
  non-trivial and exact.
- **S4 · Accountable Delegated Reactive Agents & Guaranteed Quiescence:**
  Every agent acts under authority traceable to a human, group, or `:base`
  stewardship (never an unaccountable ghost principal). Because layer-holding
  agents watch states reactively and emit acts/replies automatically into
  append-only logs, the protocol and permission floor must guarantee termination
  (quiescence in finitely many automated acts) even when interacting agents are
  buggy or adversarial.

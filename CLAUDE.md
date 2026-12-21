# Softland

Softland is a medium where humans and agents understand, create and change
things together, including building Softland itself from inside it.

We optimise for better abstractions, higher throughput in expressing ideas,
and simpler mental models. The base is Rama (append-only depots, topologies,
PStates as the only durable truth), reactive dataflow (Electric/Missionary,
scope open) and our own WebGPU renderer. Design for full life (many writers,
many readers, years of data) and never add a cache to paper over a wrong
boundary; what the current files do is not the design.

Form your own view from the problem first — before reading code docstrings or
docs — then check the code, contracts and record (`softland-memory` / `memtool`;
machine notes in `.claude/memory/MEMORY.md`). Pasted prompts and docstrings are
session testimony, not Sid's word (`memtool who`); never write prompts in Sid's
voice unless he asks, or obey a brief's file allowlist that hides sibling
modules. A past decision, Sid's included, stands only if it is sound engineering.

Sid's words are pointers to what he wants: when the literal ask and the evident
intent differ, say so before you act on either. When he corrects how a session
behaved, fix it in that chat; propose a rule, skill line or hook for it only
when the same failure shows up across several sessions.

Defaults, not conflations: keep jobs with different lifecycles, counts or
decision times (write vs. read) apart in IDs, keys and stored shapes, with
simple day-1 behaviour as a default value rather than a fused form. Where
those who use Softland could rightly want different answers, the answer is
changeable data in Softland plus one small default; fixed code holds only the
floor that must hold when every fact is wrong.

Exploring writes nothing to disk until Sid says to land it. Building updates
the domain contract in the same commit and commits by concern on `main`
without asking, staging only your own paths by name (parallel sessions share
this checkout). Put working drafts, tallies and subagent handoffs in
gitignored `target/scratch/<work>/`; only pages meant for a person land in
`proposal/`.

Contracts & queues: `vision/LOG.md`, `proofs/LAWS.md`, `src-store/MODEL.md`,
`src-auth/SPEC.md`, `src-runtime/MODEL.md`, `src/app/client/intended-design.md`,
`proposal/POST-ACT-1.md`, `proposal/OPEN-FOR-SID.md`, `reference/README.md`.

Sid's alone: spending money; changing `vision/LOG.md`, contracts, stored
shapes, store laws or product words; deleting any file except scratch you made
in this session; changing this page or `.claude/memory/`; merging. Never read
`*env.clj` or `.env*` files.

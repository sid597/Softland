# What is written beside the client's code

Applies to `src/app/client/` and `test/app/client/`. `AGENTS.md` points here.

Code is the truth of what happens. Pure tests and browser/JVM golden verifiers
are the truth of what holds. Prose beside the code stays only where it is the
one home of something; no folder-map `README.md` ladder is kept beside the code.

- **Intended render boundary, verifier commands & unimplemented edges:**
  `src/app/client/intended-design.md`. Update it in the same commit when a
  supported boundary, verifier command, or unimplemented edge changes. Where
  intended and built differ, state both explicitly — neither silently blesses a
  bug nor presents a proposal as built.
- **Namespace & function docstrings:** State computational role, owned vs.
  borrowed state (input values vs. reconstructible derived values vs. physical
  GPU resource ownership), and non-obvious shader/representation constraints.
  Small functions need small docstrings.
- **Vocabulary:** Standard graphics/ECS terms are canonical (`intended-design.md`,
  "One vocabulary").

# What is written beside the store's code

Applies to `src-store/` and `test-store/`. `AGENTS.md` points here.

Code is the truth of what happens. A check is the truth of what must hold.
Prose beside the code stays only where it is the one home of something; no
folder-map `README.md` ladder is kept beside the code.

## Where each kind of statement lives

- **What happens:** the code (`softland/store/act.clj` declares act forms and
  refusal words directly as data). Docstrings state non-obvious invariants or
  file purpose in 1–2 sentences, never retelling function bodies or callers.
- **What must hold:** an executable check under `test-store/` printing its
  sentence after `PASSED` or `FAILED` (cluster checks run behind
  `flock /mnt/data/projects/Softland/target/cluster.lock`).
- **Store laws & ratified decisions:** `proofs/LAWS.md` (with Lean machine
  conformance in `proofs/Machine/`; open post-Act-1 store calls in
  `proposal/OPEN-FOR-SID.md`; pre-15-Dec 6-part store decisions archived at
  `git show archive-2026-12-20:src-store/README.md`).
- **Non-derivable boundaries, limits, failure rules & proof non-reach:**
  `src-store/MODEL.md` and `src-store/OPEN-QUESTIONS-rama.md`. Update them in
  the same commit when a boundary, limit, or check changes; keep intended vs.
  built distinct, and keep durable cluster state, borrowed handles, and
  process-local memory distinct.

## Vocabulary & dependencies

- `"Act"`, `"depot"`, and `"lane"` (one gate's ordered line) are store terms;
  `"part"` is the unit of audience inside a lane. `"Key"` is a fact's key; a
  person's cryptographic key is a `"signing key"`; an encryption key is a
  `"lock"` — never one word for two of them.
- Load `.agents/skills/rama/SKILL.md` and `rama-pitfalls` before changing Rama
  module/read-path code. Never read `*env.clj` or `.env*` files.

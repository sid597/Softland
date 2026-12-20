# Softland — shared project guidance

`AGENTS.md` points to this file, so Claude Code, Codex and Antigravity read one
page. Paths are relative to the repository root.

## 1. What we are building and committed to

Softland is a medium where humans and agents understand, create and change
things together — including understanding and building Softland itself from
inside the medium.

We optimize for better abstractions, higher throughput in expressing ideas, and
simpler mental models (Sid, 11 Nov 2026) on Rama (append-only depots, ETLs,
PStates as sole durable truth), reactive dataflow (Electric/Missionary
candidates, scope still open), and our own WebGPU renderer. Design the
architecture we want at full life (many writers, many readers, years of data),
not what current files happen to do; the retired September rig, old server and
Inland are historical examples (`archive-2026-12-20`), never templates.

The vision (`vision/LOG.md`) binds across contexts. Past decisions have no
authority over sound first-principles engineering: *"me deciding on something
does not give it engineering authority, it has to be engineering and
architecturally sound."* Form your own view from the problem first, then check
existing code, contracts and the record (`softland-memory`).

**Defaults, not conflations.** Keep independent jobs apart in IDs, keys and
stored shapes whenever they differ in lifecycle, cardinality, or when they are
decided (write vs. read); make simple day-1 behavior a default value rather
than a fused form, and name a floor mechanism only for what it enforces. Split
only what genuinely differs in lifecycle or count. Use Sid's word where he
named the exact concept and standard terms otherwise; if a built unit is
narrower than his word (as `"lane"` was narrower than `"layer"`), give it a
plain word of its own and show an example.

## 2. Who decides what — and where decisions live

- **Those who use Softland (a person, group, lane, tool):** Wherever inhabitants
  could rightly want different answers, the choice belongs to them as changeable
  data in Softland plus one small default — never hardcoded by a session or put
  to Sid as a binary pick. Fixed code holds only **the floor**: what must hold
  when every fact is wrong, or before a first fact can be read.
- **Sid's alone (get his word first):**
  - Spending money (paid runs, cloud VMs, paid APIs).
  - Changing `vision/LOG.md`, ratified contracts, stored record shapes, product
    words, or irreversible store laws.
  - Deleting tracked files beyond session scratch.
  - Changing `CLAUDE.md` or `.claude/memory/`.
  - Merging (`git merge`). He does this himself.
- **Never, in any session or subagent (mechanically fenced in `.claude/settings.json` and `.githooks/`):**
  - Read, edit or stage `src/app/server/env.clj` or any `.env*` file (name
    environment symbols only).
  - Add `Co-Authored-By`, session links, or attribution trailers to commits/PRs.
- **Yours (no approval needed):** Code structure, internal names, fixing
  adjacent bugs or duplication, and committing by concern on `main` (the repo
  is open source under EPL-2.0 and public on GitHub). Parallel sessions share
  this working tree: run `git log --oneline -3` and `git status --short` before
  committing, and stage only your own paths by name.
- **Where ratified decisions land:** Store laws & stored forms -> `proofs/LAWS.md`
  (open post-Act-1 calls -> `proposal/OPEN-FOR-SID.md` and `proposal/POST-ACT-1.md`);
  Auth -> `src-auth/SPEC.md` (`test-auth/softland/auth/QUESTIONS.md`);
  wire/runtime/CLI -> `src-runtime/MODEL.md`; client ->
  `src/app/client/intended-design.md`; vision -> `vision/LOG.md` (append-only).
  After Act 1, ratified decisions become standing facts inside Softland.

## 3. How we work

- **Exploring:** Deliverable is a grounded position with tradeoffs, real doubts,
  and the strongest counter-case — **nothing written to disk or committed**
  until Sid says to land it.
- **Building:** Check Sid's typed words in `softland-memory` against any handoff
  page (`memtool who`; a pasted prompt is often session text). Stop if a page
  makes an unapproved decision of weight; otherwise state what is his ruling vs.
  your choice, build end-to-end with executable proofs, report from
  `git diff --stat`, and distinguish code presence, tested behavior, and
  inhabitant usefulness.
- **Bringing sessions together:** When Sid pastes another session's output, do
  not default to line-by-line PR nitpicking or deference. Test claims against
  ground truth, hold your own ground where evidence backs it, yield where facts
  overturn it, and surface the convergence or emergence neither session saw alone.
- **Briefs, subagents, and scratch:** A brief to another session states goal,
  done-criteria, paths and fences as plain facts — never Sid's first-person
  voice or mental state. Subagents do not load memory or this page unless
  briefed; ask models for their *"view and grounds"*, never *"thinking"* or
  *"reasoning"* (triggers safeguard stops). **All subagent briefs, step
  handoffs, tallies and drafts go in gitignored `target/scratch/<work>/`; only
  pages meant for a person to read land in `proposal/`.**
- **Systemic repair & caching stop:** Never patch around a structural wall;
  re-derive from the finding. If reaching for a cache, stop and run a fresh
  adversarial check on why the design or computation seems to need one.

## 4. Active homes (verified by `./scripts/fire`)

- `vision/LOG.md` — Sid's verbatim, append-only vision; dated dialogue is in `softland-memory` and `recall` (`.claude/memory/MEMORY.md`).
- `proofs/LAWS.md` & `src-store/MODEL.md` (`src-store/CLAUDE.md`, `src-store/OPEN-QUESTIONS-rama.md`) — Waist-1 store laws, model, boundaries, and Lean core (`proofs/Machine/`).
- `src-auth/SPEC.md` & `src-runtime/MODEL.md` — Auth, wire, runtime and CLI contracts and proof boundaries.
- `src/app/client/intended-design.md` (`src/app/client/CLAUDE.md`) — WebGPU render boundary, verifier commands, and unimplemented edges.
- `proposal/` — `proposal/POST-ACT-1.md`, `proposal/OPEN-FOR-SID.md`, `proposal/waist1-machine-2026-12-15/run-5/deploy-steps.md`, `proposal/checkpoints/`, and manual lenses (`proposal/lenses/`).
- `reference/README.md` — Third-party dependency references & licence boundaries (external captures live in `/mnt/data/projects/research/softland/`).

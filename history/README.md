# Softland history

Earlier implementation work, plans, reviews, experiments, research, and session
records live here. The archive preserves context that can help explain a choice,
revisit an assumption, or understand recorded evidence.

| Earlier location | Archive location |
|---|---|
| Historical work folders and reports from `docs/` | [docs/](docs/) |
| `OLD DOCS/` | [old-docs/](old-docs/) |
| `docs/below-the-waist/` | [Rendering and authored-material exploration](docs/below-the-waist/) |
| `docs/meta/` | [Parallel build-and-review workflow experiment](workflow-experiments/parallel-build-review/README.md) |
| Original `docs/build-softland-in-softland/` records | [Inland build history](docs/build-softland-in-softland/) (Inland tree retired in commit `82ad683f`, preserved in git history at `269393cf`). |
| `src/proposal/first-record-2026-09-20/` research files, pilot, first handoff and Codex line-range mechanics | [First-record research](proposals/first-record-2026-09-20/README.md) and [corners/](proposals/first-record-2026-09-20/corners/). |
| `docs/decisions.md`, retired 18 November 2026 | [docs/decisions.md](docs/decisions.md). Its render-boundary section continues as [the client's intended design](../src/app/client/intended-design.md); what Sid decided, and why, is read from the record. |
| `docs/carry-on.md`, a session's reading of the vision log through 7 September 2026, retired 18 November 2026 | [docs/carry-on.md](docs/carry-on.md) |
| Seventeen notes from `.claude/memory/` on how Sid works and on earlier cases, retired 18 November 2026 | [memory-notes/](memory-notes/) |
| Nine skills from `.agents/skills/`, retired 22 November 2026: the cross-model review loop (`ask-codex-for-feedback`, `ingest-codex-feedback`, `review-cross-model-artifact`), `deliver-like-a-staff-level-product-architect`, `investigation-fence`, `work-package`, `atomize`, `mvp-dev` and `pr-video` | [skills/](skills/) |
| Three Rama skills from `.agents/skills/`, folded into `rama-pitfalls` and retired 22 November 2026: `think-in-rama`, `rama-retro` and `rama-retro-lens` | [skills/](skills/) |
| Persona self-check skills (`am-i-losing-myself`, `second-order-mirror`, both lanes) and superseded `.claude/skills/reactive_master.md`, retired 22 November 2026 | [skills/](skills/) |
| `src/proposal/due-diligence-lens-2026-11-30/`, Carbon's proposal to add four axes, an assumption-breaker and a closing demand to `design-pitfalls`, retired 30 November 2026 | [The proposal](proposals/due-diligence-lens-2026-11-30/PROPOSAL.md); what was landed in its place is in [design-pitfalls](../.agents/skills/design-pitfalls/SKILL.md) (commits `e524be09` and `936def69`). |
| `docs/how-we-got-here.md`, selective account of the path from the rendering work to the Inland build, retired 19 December 2026 | [docs/how-we-got-here.md](docs/how-we-got-here.md) |
| `src/proposal/runtime-2026-11-21/`, the 21 November runtime & store spine proposal and build records, retired 19 December 2026 | [proposals/runtime-2026-11-21/](proposals/runtime-2026-11-21/); Auth's live contract continues as [src-auth/SPEC.md](../src-auth/SPEC.md). |
| `src/proposal/waist1-laws-graph-2026-12-16/`, the 16 December ontology and Mira JSON-LD canvas graph of the 60 Waist-1 laws, retired 19 December 2026 | [proposals/waist1-laws-graph-2026-12-16/](proposals/waist1-laws-graph-2026-12-16/) |
| Answered/superseded December 2026 proof files (`PASS-3.md`, `PATH2-BUILD-SPEC.md`, `waist1-abstraction/`, `third-run-for-sid.md`, `softland-decisions/`, and Dec 10 pre-Waist-2 `gemini` files), retired 19 December 2026 | [proofs-2026-12/](proofs-2026-12/); live laws, Lean machine, Waist-2 designs, and unanswered choices remain in [proofs/](../proofs/). |
| Five October–November 2026 proposal directories (`backend-on-rama-2026-10-02/`, `first-maker-2026-10-14/`, `levels-2026-10-21/`, `design-pitfalls-review-2026-11-26/`, `permissions-2026-11-27/`), archived 20 December 2026 after extracting all remaining unanswered post-Act-1 questions | [proposals/](proposals/); remaining open questions continue in [POST-ACT-1.md](../src/proposal/POST-ACT-1.md), [OPEN-FOR-SID.md](../src/proposal/OPEN-FOR-SID.md), and [src-store/OPEN-QUESTIONS-rama.md](../src-store/OPEN-QUESTIONS-rama.md). (Eighteen finished Sep–Nov proposal builds such as `rig-2026-09-25` and `frame-2026-09-15` were removed in commit `4e4d8996` and remain in git history at `269393cf`.) |

[How we got here](docs/how-we-got-here.md) provides a selective account of the
questions and changes leading to Inland. The workflow experiment is preserved
for examination; it is not a standing procedure or a required session boot.

Begin ordinary work with [the current documentation](../docs/README.md) and the
relevant source maps. Consult the archive when a specific question needs it.
Historical labels such as "current", "binding", "approved", or "next" describe
the record's original context; they do not establish present requirements or
authorize work now. Archiving a record does not decide whether all of its ideas
are obsolete or all of its proposed work was completed.

`BETS.md` is retired; mentions of it in historical records, quoted prompts and
frozen benchmark material refer to that earlier document, not to current
guidance.

Check implementation claims against current code. Retain useful reasoning with
its assumptions and evidence limits when carrying it into current explanations.
Surface differences from the intended system in conversation, rooted in
[the vision log](../vision/LOG.md).

Records retain their original wording and historical path references except for
navigation links and executable path references repaired during the move.
Some paths already referred to earlier layouts before archival; their presence
does not imply that the referenced file exists in this checkout.

---
name: reference-subagents-in-this-harness
description: "Orchestrating background subagents: clean stopping, saving final reports, briefs in target/scratch/, notification wake cost, worktrees, and cluster.lock"
metadata:
  node_type: memory
  type: reference
---

- **`TaskStop` drops reports:** Killing a subagent mid-step returns only its last line and leaves uncommitted edits in its worktree. To stop cleanly, message it first (finish current unit, commit whole work or `"WIP:"`, report) and wait for its reply.
- **Save important reports immediately:** A subagent's final message may be the only copy if sandbox/permissions blocked its file write.
- **Briefs & handoffs as files in `target/scratch/<work>/`:** Point subagents to a brief file in gitignored `target/scratch/<work>/` (survives reboots unlike `/tmp`, and avoids flooding `proposal/`).
- **Notification cost:** Every background completion wakes the orchestrator over its full context. Prefer fewer, longer-running subagents and keep orchestrator context lean.
- **Context & locks:** Subagents load root `CLAUDE.md` and do not load `.claude/memory/`. Isolate parallel builders in git worktrees (`git worktree add -b <branch> /mnt/data/projects/Softland-<name> main`), and serialize all Rama cluster proofs behind `flock /mnt/data/projects/Softland/target/cluster.lock`.

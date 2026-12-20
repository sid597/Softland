# Memory index

Facts about this machine and its tools that a session would otherwise have to
rediscover. Each line says when to open the note. What Sid says needs no note:
it is in the record when he types it. A new note goes in only on his word.

## The record and cross-session pastes

- [The record: softland-memory](reference-softland-memory.md) — Sid's exact words, their order and who wrote what, since March 2026: six tools through `memtool`.
- [Recall](reference-recall-prompt-memory.md) — past conversations across Claude Code and Codex, by meaning and for older history.
- [Pastes and provenance](feedback-a-pasted-prompt-is-not-sids-word.md) — a pasted prompt is often session text: check `memtool who` before attributing a scope cut to Sid; when he brings another session's view, hold independent ground and aim for convergence (`CLAUDE.md` §3).

## The machine and the tools

- [Safeguard stops](reference-safeguard-stops.md) — when a response is stopped by a safeguard: what triggered stops, how to list them from transcripts, and what to avoid.
- [Parallel sessions share the working tree](feedback-parallel-sessions-share-the-working-tree.md) — before each commit, and how to stage only your hunks when another session has uncommitted lines in the same file.
- [Store proof runs and the shell](reference-store-proof-runs-and-the-shell.md) — zsh quoting, `flock /mnt/data/projects/Softland/target/cluster.lock`, no source edits mid-sequence, and never opening `raw-` log files.
- [Subagents in this harness](reference-subagents-in-this-harness.md) — stopping subagents cleanly, `target/scratch/<work>/` for subagent briefs/handoffs, notification cost, worktrees, and the cluster lock.
- [A build prompt is a brief](feedback-a-build-prompt-is-a-brief.md) — plain third-person briefs for new sessions (no first-person voice or state of mind); `proposal/lenses/prompt-maker.md` is manual-only for thread continuation.

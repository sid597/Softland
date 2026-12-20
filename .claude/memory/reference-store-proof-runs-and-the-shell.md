---
name: reference-store-proof-runs-and-the-shell
description: "Running Clojure proofs from the Bash tool: shell is zsh (unquoted variables do not word-split), no source edits while a multi-JVM proof sequence is still starting JVMs, no foreground sleep"
metadata:
  node_type: memory
  type: reference
---

- **Shell is `zsh`:** An unquoted `$var` is not split into words (`for p in "a b"; do set -- $p` puts `"a b"` in `$1` and leaves `$2` empty). Wrap word-splitting loops in `bash -c '...'` or call a helper function with explicit arguments.
- **Multi-JVM proof sequences:** Each `clojure -M:...` invocation reads source from disk when its JVM starts. Do not edit `src-*` or `test-*` while a sequential proof batch still has JVMs left to start (or run baselines from a detached worktree).
- **Long runs & logs:** Foreground `sleep` is blocked; background long proof runs and wait for completion notifications. Never read `raw-*` full stdout dumps under `runs/`.

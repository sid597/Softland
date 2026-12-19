# Lean 4 Toolchain & Build Reference (`04-lean/`)

## Installed Versions

- **Toolchain (`lean-toolchain` & `elan default`)**: `leanprover/lean4:v4.36.0`
- **`elan --version`**: `elan 4.5.0` (`/home/linuxbrew/.linuxbrew/bin/elan`)
- **`lean --version`**: `Lean (version 4.36.0, x86_64-unknown-linux-gnu, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, Release)`
- **`lake --version`**: `Lake version 5.0.0-src+611c117 (Lean version 4.36.0)`

## `PATH` Setup

`/home/linuxbrew/.linuxbrew/bin` is on the default workspace `PATH` and proxies directly to `~/.elan/toolchains/leanprover--lean4---v4.36.0/bin/`. For minimal non-login shells, export:

```bash
export PATH="/home/linuxbrew/.linuxbrew/bin:$HOME/.elan/bin:$PATH"
```

## Package Configuration

- **Directory**: `/mnt/data/projects/Softland/proofs/gemini/04-lean/`
- **Dependencies**: Pure Lean 4 + bundled `Std` (`Std.Data.*`, etc.) only — **zero external Lake dependencies** (`packages = []`, no `mathlib`), fast compilation, `#eval`-compatible.
- **Compiler Options (`lakefile.toml`)**:
  - `autoImplicit = false`
  - `relaxedAutoImplicit = false`
- **Targets**:
  - `Softland` (root `Softland.lean`, modules under `Softland/`, including `Softland/Smoke.lean`)
  - `Smoke` (root `Smoke.lean` pre-existing smoke target)

## Build & Verification Commands

Incremental build (zero warnings, exit 0):

```bash
cd /mnt/data/projects/Softland/proofs/gemini/04-lean && lake build
```

Full clean rebuild (replays `#eval` and `#print axioms` diagnostics across all modules):

```bash
cd /mnt/data/projects/Softland/proofs/gemini/04-lean && lake clean && lake build
```

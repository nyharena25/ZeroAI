# Instructions for AI agents working on ZeroAI

The full rules are `../ZeroOS/AGENTS.md` in the sibling checkout of the ZeroOS design repository; they win on any conflict with this file. This file is the short version for this repository (OS-107).

## What this repository is

Zero's runtime, restarted in Rust (AG-32): one Cargo workspace, one crate per component under `crates/` (AG-119), Go MCP servers under `go/`, Python only under `workers/` inside sandboxed workers. The target tree is `../ZeroOS/docs/project-tree.md`, section 6.

## Before you write code

- No code for a component before its design document is approved by a decision row (`../ZeroOS/docs/agent/components/`). If the code shows the design is wrong, stop and change the design first.
- Every component ships with its documentation: a `README.md` in its crate, user, developer and interface guides under `docs/`, doc comments on every public item, a `MAINTAINERS.md` entry and a `CHANGELOG.md` line (`../ZeroOS/AGENTS.md` section 11).
- Every crate sets `[lints] workspace = true`; `missing_docs` is denied.

## Checks

Inside the `zeroos-dev` box (`../ZeroOS/tools/dev/distrobox.ini`):

```bash
just check
```

It runs, as CI does: rustfmt, clippy with warnings as errors, tests, the documentation gate, cargo-deny licences, the Python-location check, `git diff --check`, the forbidden-file guard and gitleaks. Paste its output in your delivery report; mark any step you could not run `NOT RUN` with the reason.

## Git

- Branches: `agent/<agent>/<area>` or `fix/<agent>/<ticket>`; never work on `main`; no `develop` branch.
- Conventional Commits; add files by name, never `git add -A`.
- Never commit: `.env` files, tokens, keys, passwords, local databases, `.venv`, model files (`.gguf`), 3D sources and exports (`.blend`, `.glb`, `.vrm`), archives, or files over 5 MB. The CC0 stand-in model stays in `crates/*/assets/dev/`, ignored by git.
- Push or merge only when the owner asks. The owner's avatar assets never enter this public repository (AG-71).

## Security model you must not break

No permanent root and no arbitrary shell for Zero; tools only through the MCP gateway; cloud AI only gets cloud-allowed data; R2 needs an overlay card and R3 needs polkit.

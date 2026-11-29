# ZeroAI

ZeroAI is the runtime of **Zero**, the local assistant of ZeroOS: a personal, AI-native Linux system for one laptop. Zero talks and listens in French and English, manages the laptop's resources, acts on programs only through approved tools, keeps private data local, and shows itself as a 3D character on the desktop.

## Status

**Restarting in Rust (AG-32).** The Python 0.1 skeleton is archived under the tag `archive/python-0.1`, and the earlier Python project under `archive/python-bootstrap`. This repository now holds the empty Rust workspace, its CI and its rules. Each component lands as one crate under `crates/` once its design document is approved (AG-119). The first is the avatar, `zeroai-avatar` (AG-36, AG-118).

## Design

Every component is specified before any code, in the ZeroOS design repository (private): one design document per component, with its decision rows (AG-xx for the agent layer). The target folder tree of this repository is in that repository's `docs/project-tree.md`, section 6. How the repository is built and checked is in its `docs/development-environment.md` (OS-114; this repository's CI: AG-173, AG-176, AG-177).

## Build and check

Inside the `zeroos-dev` box, from the repository root:

```bash
just check
```

The developer guide is [docs/dev/README.md](docs/dev/README.md). User and interface guides (`docs/user/`, `docs/api/`) are added with the first component that has a user-facing part or an interface.

## Licence and maintainers

Apache-2.0 ([LICENSE](LICENSE)). Maintainers: [MAINTAINERS.md](MAINTAINERS.md). Rules for contributors and AI agents: [AGENTS.md](AGENTS.md).

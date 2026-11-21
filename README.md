# ZeroAI

> **Design status (2026-11-22).** This skeleton follows the 0.1 design (Debian 13, Python, Ollama, a loopback HTTP API, a `systemd --user` service). The ZeroOS design has since moved: the OS is a signed Fedora bootc image with KDE Plasma (`docs/os/` in the ZeroOS repository), and the agent layer (`docs/agent/`) runs `zeroai-core` as a system service under its own user and uses `llama-server`. **Decided on 2026-11-22: ZeroAI's core is restarted in Rust in phase P2 (decision AG-32); this Python skeleton is archived under a tag when the Rust workspace starts, and Python stays only inside sandboxed workers.** The target-platform table below describes the 0.1 design.

ZeroAI is the local-first assistant runtime planned for **ZeroOS**, a Debian 13 (Trixie)
distribution with KDE Plasma. It is developed in this repository, independently of ZeroOS.

## Current status

**Pre-alpha: project bootstrap only (Phase 01).** There is no assistant functionality yet.

Implemented today:

- an importable `zeroai` Python package with a single version source (`src/zeroai/version.py`);
- a `zeroai` command that prints help or its version, and nothing else;
- tooling: Ruff (lint and format), mypy (strict), pytest with coverage, Bandit;
- a GitHub Actions workflow running those checks on Python 3.13.

Not implemented (planned for later phases, see
[`docs/architecture/overview.md`](docs/architecture/overview.md)): local API, Ollama chat,
tool registry, approval workflow, system monitoring, desktop UI and the `systemd --user` service.

## Target platform

| Item | Value |
|---|---|
| OS | Debian 13 Trixie, AMD64 (development on Ubuntu 24.04) |
| Desktop | KDE Plasma, Wayland targeted |
| Python | 3.13 baseline |
| Hardware reference | 16 GB RAM, Intel iGPU + NVIDIA RTX 4060 (8 GB VRAM) |

## Quick start

Requires [uv](https://docs.astral.sh/uv/). Full instructions and a non-uv alternative are in
[`docs/development/setup.md`](docs/development/setup.md).

```bash
uv python install 3.13
uv sync --all-groups --python 3.13
uv run zeroai --version
```

## Checks

```bash
uv run ruff check .
uv run ruff format --check .
uv run mypy src tests
uv run pytest --cov=zeroai --cov-report=term-missing
```

## License

Licensed under the [Apache License, Version 2.0](LICENSE).

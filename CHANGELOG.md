# Changelog

User-visible changes per version, including breaking changes and migrations.

## Unreleased

- Restart in Rust (AG-32): the Python 0.1 skeleton is archived under the tag `archive/python-0.1`; the repository holds an empty Cargo workspace.
- CI on every pull request: rustfmt, clippy, tests, documentation gate, cargo-deny licences, Python-location check, whitespace, forbidden files and gitleaks (AG-173, AG-176).
- Toolchain pinned to Rust 1.100.1 (AG-177).
- Added `ui/zeroai-app/` (A1 UI-only full-screen Qt 6/QML + `cxx-qt` desktop workspace, AG-291, AG-292): 5 modes (`Chat`, `Code`, `Studio`, `Browser`, `Talk`), collapsible sidebar and Context Inspector, 4 ZeroOS themes, draggable Mini-Body with private-layer fallback, `~/.config/zeroai/app-ui.toml` persistence, packaging units, and user/dev/API docs.

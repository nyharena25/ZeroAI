# Changelog

User-visible changes per version, including breaking changes and migrations.

## Unreleased

- Restart in Rust (AG-32): the Python 0.1 skeleton is archived under the tag `archive/python-0.1`; the repository holds an empty Cargo workspace.
- CI on every pull request: rustfmt, clippy, tests, documentation gate, cargo-deny licences, Python-location check, whitespace, forbidden files and gitleaks (AG-173, AG-176).
- Toolchain pinned to Rust 1.100.1 (AG-177).

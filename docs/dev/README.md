# Developer guide

How to build and check ZeroAI from a clean machine. The design of this environment is ZeroOS `docs/development-environment.md` (OS-114).

## 1. Checkouts

The ZeroOS repositories are siblings under `~/dev/zeroos/` (OS-94):

```text
~/dev/zeroos/
├── ZeroOS/          design repository (private): rules, designs, the box definition
├── ZeroAI/          this repository
├── zeroos-image/
└── zeroos-shell/
```

## 2. The build box

All builds run in the distrobox `zeroos-dev` (Fedora 45 toolbox image). With the design repository beside this one:

```bash
distrobox assemble create --file ../ZeroOS/tools/dev/distrobox.ini
```

```bash
distrobox enter zeroos-dev -- ../ZeroOS/tools/dev/install-rustup.sh
```

Without access to the design repository, create a `fedora-toolbox:45` distrobox and install these packages, which the box file lists:

| Purpose | Fedora packages |
|---|---|
| Rust build dependencies | `wayland-devel libxkbcommon-devel vulkan-loader-devel mesa-vulkan-drivers alsa-lib-devel systemd-devel gcc-c++` |
| Checks | `just ShellCheck gitleaks git curl` |

Then install rustup from rust-lang.org with `--default-toolchain none`, after checking `rustup-init` against its published `.sha256`. The toolchain itself (Rust 1.100.1 with rustfmt and clippy) is installed by rustup on the first `cargo` call, from `rust-toolchain.toml`. `cargo-deny` comes from its GitHub release, version 0.22.2, as in CI.

## 3. Checks

```bash
just check
```

| Step | Target | Fails when |
|---|---|---|
| Formatting | `just fmt` | rustfmt would change a file |
| Lints | `just clippy` | any clippy warning |
| Tests | `just test` | a unit, integration or doc test fails |
| Documentation gate | `just doc` | a public item has no doc comment (`missing_docs` denied) or rustdoc warns |
| Licences | `just deny` | a dependency licence is not in `deny.toml` |
| Language | `just language` | a `.py` file outside `workers/` |
| Whitespace | `just diff-check` | trailing spaces or conflict markers since the base commit |
| Forbidden files | `just files` | a forbidden file type or a file over 5 MB |
| Secrets | `just secrets` | gitleaks finds a secret |

While `crates/` holds no crate, the five cargo steps print `SKIPPED: no crate in crates/ yet`: cargo refuses a workspace without members. They run as soon as the first crate lands.

`BASE` sets the base commit of the last three steps (default `origin/main`); CI sets it to the pull request's base.

## 4. Adding a crate

1. Its design document is approved (a decision row in ZeroOS).
2. `crates/<name>/Cargo.toml` uses `edition.workspace = true`, `license.workspace = true`, `repository.workspace = true` and `[lints] workspace = true`.
3. The crate has its `README.md`, and the repository gets its user, developer and interface guides, a `MAINTAINERS.md` row and a `CHANGELOG.md` line in the same pull request.

## 5. CI and updates

`.github/workflows/ci.yml` runs the steps above on every pull request and on pushes to `main`, with every action pinned by commit hash and every tool pinned with its checksum (OS-97). Dependabot proposes grouped action and Cargo updates monthly (OS-113); the toolchain is raised by hand.

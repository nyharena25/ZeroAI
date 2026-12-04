# `zeroai-app` Developer Guide

## Clean-machine setup

Use the `zeroos-dev` Fedora 45 distrobox (`../ZeroOS/tools/dev/distrobox.ini`), which provides Rust `1.100.1`, `cargo-deny 0.22.2`, Qt `6.11.2`, and `cmake`.

## Build and run

Inside `zeroos-dev`:

```bash
cargo build -p zeroai-app
./target/debug/zeroai-app --windowed --standalone
```

CLI options:

- `--mode <chat|code|studio|browser|talk>`: start on a specific mode.
- `--windowed`: open as a normal window instead of full screen (`Window.FullScreen`).
- `--standalone`: skip probing `/run/zeroai/session.sock`.
- `-h, --help`: print usage and exit `0`.

For headless CI or verification without a display server:

```bash
QT_QPA_PLATFORM=offscreen timeout 4s ./target/debug/zeroai-app --standalone --windowed
```

## Checks and documentation rules

Run all repository checks from the root:

```bash
just check
```

Code conventions:

- Every public Rust module, type, field, and function requires `///` / `//!` doc comments (`#![deny(missing_docs)]` via `[lints] workspace = true`).
- Every QML property, signal, and function in `ui/zeroai-app/qml/*.qml` requires JSDoc-style `/** ... */` comments (`../ZeroOS/AGENTS.md` section 11.2).
- Never add `QtWebEngine`, Electron, Node, Python, NVML calls, or owner artwork into `ui/zeroai-app/`.

## Packaging

- Desktop entry: `packaging/desktop/org.zeroos.zeroai.app.desktop`
- User unit: `packaging/systemd/user/zeroai-app.service` (`Slice=zeroai-session.slice`, `PrivateNetwork=yes`)

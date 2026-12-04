# `zeroai-app`

Full-screen Qt 6/QML desktop workspace for Zero (`ui/zeroai-app/`), built with Rust and `cxx-qt`.

## Why it exists

`zeroai-app` provides Zero's dedicated workspace launched with `Meta+6` (`OS-199`), the status bar `ZeroAI` pill (`OS-65`), or the Workspaces Overview. While full screen, Plasma hides the navigation spine and bottom dock (`OS-42`, `OS-202`). It complements — and does not replace — the `Meta+Z` quick panel (`zeroai-overlay`).

## Status

- **Phase A1 (implemented here):** Standalone UI-only surface runnable without `zeroai-core`. All five top-bar modes (`Chat`, `Code`, `Studio`, `Browser`, `Talk`), sidebar views (`Projects`, `Tools & Skills`, `Settings`), Context Inspector, and draggable Mini-Body navigate cleanly and display honest `"Not connected yet"` empty states.
- **Version 2 (2026-12-05, proposed):** a resident layer-shell surface under the status bar (no title bar; a second launch toggles it over `$XDG_RUNTIME_DIR/zeroai-app.sock`; switching Space hides it), a flat layout after Google AI Studio with Run settings holding every parameter of Zero, artifacts in a panel beside the chat as in Claude (`--open <file>`), the theme following the desktop, real data only, "Coming soon" with the phase on every part not built, and Zero's mini body bottom right. Design: section 17 of the design document.
- **Phase P2–P5 (planned):** `session.sock` v2 client (`AG-278`), polkit history unlock (`OS-194`), diff/worktree runner (`AG-249`), Studio MCP workflows, isolated BrowserOS microVM control (`AG-96`), and FR/EN voice (`AG-17`).

## Design document and decision rows

- Design document: `../ZeroOS/docs/agent/components/zeroai-app.md` (Version 1, **Approved** by `AG-291`, 2026-12-04).
- Decision rows: `AG-291`, `AG-292`, `AG-250` (amended), `AG-152`, `AG-258`–`AG-278`, `OS-42`, `OS-199`, `OS-202`.
- Documentation: [User guide](../../docs/user/zeroai-app.md), [Developer guide](../../docs/dev/zeroai-app.md), [Config reference](../../docs/api/zeroai-app-config.md), [D-Bus planned interface](../../docs/api/zeroai-app-dbus.md).

## Maintainer

Maintained by the owner ([MAINTAINERS.md](../../MAINTAINERS.md)).

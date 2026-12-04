# ZeroAI App User Guide

`zeroai-app` is Zero's full-screen desktop application, opened with `Meta+6` or the `ZeroAI` button in the top status bar.

## Modes

Switch modes from the top bar or with keyboard shortcuts:

| Mode | Shortcut | Purpose |
|---|---|---|
| **Chat** | `Ctrl+1` | Conversations, plain-text drafts (`AG-261`), R1/R2 approval cards, composer (`Enter` steers, `Queue` queues) |
| **Code** | `Ctrl+2` | Worktree plans, diff review (`P5`), sandboxed `exec.run` runner, and launchers for VS Code and Konsole |
| **Studio** | `Ctrl+3` | Native **Artifacts**, **Images** (with Artcraft handoff), **Video** (Intel VAAPI), **Sound**, and **ZeroAI Apps** |
| **Browser** | `Ctrl+4` | Control panel for the isolated BrowserOS microVM (`AG-96`, `P5`) |
| **Talk** | `Ctrl+5` | French and English voice stage (`P3`) |

## Panels and controls

- **Left Sidebar (`Ctrl+B`)**: `New Chat`, `Projects`, `Artifacts & Media`, `Tools & Skills`, conversation list (`Unlock` triggers polkit once `zeroai-core` is connected), `Settings`, and one-click red **Emergency Stop** (`SR-33`).
- **Right Context Inspector (`Ctrl+I`)**: Environment, passive health (`/run/zeroos/health.json`), Context meter, privacy class, passive RTX 4060 status, Connectors, and Outputs.
- **Draggable Mini-Body**: Toggle from the top bar or Settings; drag inside the window to reposition, or click **Reset Corner** in Settings.
- **Themes (`Ctrl+T`)**: Cycles `Carbon Dusk` (`carbon`), `Alabaster` (`light`), `Arctic Slate` (`nord`), and `Obsidian Violet` (`violet`).

## Standalone UI mode ("Not connected yet")

Before `zeroai-core` and P2–P5 services are installed, `zeroai-app` runs in standalone UI mode. Disconnected panels display `"Not connected yet"` rather than placeholder or sample figures.

## Settings, defaults, and undo

- UI layout settings (`sidebar_open`, `inspector_open`, `mini_visible`, `mini_x`, `mini_y`, `last_mode`, `studio_submode`, `theme`) are saved in `~/.config/zeroai/app-ui.toml` (mode `0600`).
- Deleting `~/.config/zeroai/app-ui.toml` or clicking **Reset Corner** restores defaults safely.
- No conversation text is stored by `zeroai-app`.

## Common messages

| Message | Meaning | How to resolve |
|---|---|---|
| `"Not connected yet"` | `/run/zeroai/session.sock` is absent (`zeroai-core` is not running) | Start `zeroai-core` (available from Phase P2) |
| `"Could not launch ..."` | `code`, `konsole`, or `artcraft` is not on `PATH` | Install the target application or launch it manually |
| `"History unlock requires polkit..."` | Unlocking older history requires `zeroai-core` and `org.zeroos.zeroai.read-history` | Connect `zeroai-core` and enter your password when prompted |

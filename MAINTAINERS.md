# Maintainers

The owner maintains every component and path of this repository (AGENTS.md section 11.3, OS-48); agents are named only as last writer. `.github/CODEOWNERS` points every path to the owner.

| Component | Paths | Maintainer | Design document | Decision rows | Last agent writer |
|---|---|---|---|---|---|
| Repository tooling (workspace, CI, checks) | `Cargo.toml`, `rust-toolchain.toml`, `deny.toml`, `justfile`, `ci/`, `.github/` | The owner | ZeroOS `docs/development-environment.md` | OS-97 to OS-113, AG-173 to AG-177 | Claude Code |
| `zeroai-app` (full-screen desktop app, A1 UI-only) | `ui/zeroai-app/`, `packaging/desktop/org.zeroos.zeroai.app.desktop`, `packaging/systemd/user/zeroai-app.service`, `docs/user/zeroai-app.md`, `docs/dev/zeroai-app.md`, `docs/api/zeroai-app-*.md` | The owner | ZeroOS `docs/agent/components/zeroai-app.md` | AG-250, AG-291, AG-292 | Antigravity |

Components are added here as their crates land.

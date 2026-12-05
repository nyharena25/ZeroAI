//! Full-screen Qt/QML desktop workspace for ZeroAI (`AG-291`).
//!
//! In phase A1, `zeroai-app` runs standalone without `zeroai-core`, keeping all modes
//! navigable with honest `"Not connected yet"` empty states and persisting only UI
//! layout preferences in `~/.config/zeroai/app-ui.toml`.

pub mod bridge;
pub mod cli;
pub mod config;
pub mod health;
pub mod instance;

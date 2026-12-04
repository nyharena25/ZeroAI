//! Persistence for `~/.config/zeroai/app-ui.toml` (UI layout preferences only).
//!
//! Conversation transcripts and memory entries are never stored by `zeroai-app` (`AG-262`).

use crate::cli::AppMode;
use serde::{Deserialize, Serialize};
use std::fs;
use std::io::{self, Write};
use std::path::{Path, PathBuf};

/// Maximum config file size read from disk (16 KiB).
const MAX_CONFIG_BYTES: u64 = 16 * 1024;

/// Allowed Studio sub-modes.
const VALID_STUDIO_SUBMODES: &[&str] = &["artifact", "image", "video", "sound", "apps"];

/// Allowed ZeroOS desktop themes; `auto` follows the desktop's colour scheme.
const VALID_THEMES: &[&str] = &["auto", "carbon", "light", "nord", "violet"];

/// Allowed transcript density modes (Claude Code style).
const VALID_DENSITIES: &[&str] = &["summary", "normal", "verbose"];

/// Allowed model routing policies (Google AI Studio Run Settings style).
const VALID_ROUTING: &[&str] = &["auto", "local", "cloud_fallback"];

/// UI-only layout configuration persisted in `~/.config/zeroai/app-ui.toml`.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct AppUiConfig {
    /// Whether the left sidebar is expanded.
    pub sidebar_open: bool,
    /// Whether the right Context Inspector is expanded.
    pub inspector_open: bool,
    /// Whether the draggable chibi Mini-Body widget is visible.
    pub mini_visible: bool,
    /// Normalized horizontal Mini-Body position (`0.0..=1.0`).
    pub mini_x: f64,
    /// Normalized vertical Mini-Body position (`0.0..=1.0`).
    pub mini_y: f64,
    /// Last active top-bar mode (`chat`, `code`, `studio`, `browser`, `talk`).
    pub last_mode: String,
    /// Last active Studio sub-mode (`artifact`, `image`, `video`, `sound`, `apps`).
    pub studio_submode: String,
    /// Selected ZeroOS theme (`auto` follows the desktop, or `carbon`, `light`, `nord`, `violet`).
    pub theme: String,
    /// Transcript density (`summary`, `normal`, `verbose`).
    pub transcript_density: String,
    /// Model routing policy (`auto`, `local`, `cloud_fallback`).
    pub routing_policy: String,
}

impl Default for AppUiConfig {
    fn default() -> Self {
        Self {
            sidebar_open: true,
            inspector_open: true,
            mini_visible: true,
            mini_x: 0.99,
            mini_y: 0.80,
            last_mode: String::from("chat"),
            studio_submode: String::from("artifact"),
            theme: String::from("auto"),
            transcript_density: String::from("normal"),
            routing_policy: String::from("auto"),
        }
    }
}

impl AppUiConfig {
    /// Clamps numeric coordinates and normalizes enum strings to safe defaults.
    pub fn sanitize(&mut self) {
        if !self.mini_x.is_finite() {
            self.mini_x = 0.99;
        }
        if !self.mini_y.is_finite() {
            self.mini_y = 0.80;
        }
        self.mini_x = self.mini_x.clamp(0.0, 1.0);
        self.mini_y = self.mini_y.clamp(0.0, 1.0);

        if AppMode::parse(&self.last_mode).is_none() {
            self.last_mode = String::from("chat");
        } else {
            self.last_mode = self.last_mode.trim().to_ascii_lowercase();
        }

        let sub = self.studio_submode.trim().to_ascii_lowercase();
        if VALID_STUDIO_SUBMODES.contains(&sub.as_str()) {
            self.studio_submode = sub;
        } else {
            self.studio_submode = String::from("artifact");
        }

        let theme = self.theme.trim().to_ascii_lowercase();
        if VALID_THEMES.contains(&theme.as_str()) {
            self.theme = theme;
        } else {
            self.theme = String::from("auto");
        }

        let density = self.transcript_density.trim().to_ascii_lowercase();
        if VALID_DENSITIES.contains(&density.as_str()) {
            self.transcript_density = density;
        } else {
            self.transcript_density = String::from("normal");
        }

        let routing = self.routing_policy.trim().to_ascii_lowercase();
        if VALID_ROUTING.contains(&routing.as_str()) {
            self.routing_policy = routing;
        } else {
            self.routing_policy = String::from("auto");
        }
    }
}

/// Resolves `$XDG_CONFIG_HOME/zeroai/app-ui.toml` (or `$HOME/.config/zeroai/app-ui.toml`).
#[must_use]
pub fn default_config_path() -> Option<PathBuf> {
    if let Ok(xdg) = std::env::var("XDG_CONFIG_HOME")
        && !xdg.trim().is_empty()
    {
        return Some(PathBuf::from(xdg).join("zeroai").join("app-ui.toml"));
    }
    std::env::var_os("HOME").map(|home| {
        PathBuf::from(home)
            .join(".config")
            .join("zeroai")
            .join("app-ui.toml")
    })
}

/// Loads configuration from `path`, falling back to defaults on missing or invalid files.
#[must_use]
pub fn load_from_path(path: &Path) -> AppUiConfig {
    let Ok(meta) = fs::metadata(path) else {
        return AppUiConfig::default();
    };
    if meta.len() > MAX_CONFIG_BYTES {
        eprintln!(
            "zeroai-app: ignoring {} ({} bytes exceeds {} byte cap)",
            path.display(),
            meta.len(),
            MAX_CONFIG_BYTES
        );
        return AppUiConfig::default();
    }
    let Ok(raw) = fs::read_to_string(path) else {
        return AppUiConfig::default();
    };
    match toml::from_str::<AppUiConfig>(&raw) {
        Ok(mut cfg) => {
            cfg.sanitize();
            cfg
        }
        Err(err) => {
            eprintln!(
                "zeroai-app: invalid {}, using defaults: {err}",
                path.display()
            );
            AppUiConfig::default()
        }
    }
}

/// Atomically writes `cfg` to `path` with owner-only (`0600`) permissions.
///
/// # Errors
///
/// Returns an I/O error if the parent directory cannot be created or the temp file cannot
/// be written, synced, permissioned, or renamed.
pub fn save_to_path(path: &Path, cfg: &AppUiConfig) -> io::Result<()> {
    let mut clean = cfg.clone();
    clean.sanitize();
    let encoded = toml::to_string_pretty(&clean)
        .map_err(|err| io::Error::new(io::ErrorKind::InvalidData, err))?;

    let parent = path
        .parent()
        .ok_or_else(|| io::Error::new(io::ErrorKind::InvalidInput, "config path has no parent"))?;
    fs::create_dir_all(parent)?;

    let file_name = path
        .file_name()
        .and_then(|s| s.to_str())
        .unwrap_or("app-ui.toml");
    let tmp_path = parent.join(format!(".{file_name}.tmp.{}", std::process::id()));

    {
        let mut file = fs::File::create(&tmp_path)?;
        #[cfg(unix)]
        {
            use std::os::unix::fs::PermissionsExt;
            file.set_permissions(fs::Permissions::from_mode(0o600))?;
        }
        file.write_all(encoded.as_bytes())?;
        file.sync_all()?;
    }
    fs::rename(&tmp_path, path)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::{SystemTime, UNIX_EPOCH};

    fn temp_dir(label: &str) -> PathBuf {
        let nanos = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map_or(0, |d| d.as_nanos());
        let dir = std::env::temp_dir().join(format!("zeroai-app-test-{label}-{nanos}"));
        fs::create_dir_all(&dir).unwrap();
        dir
    }

    #[test]
    fn round_trip_and_permissions() {
        let dir = temp_dir("roundtrip");
        let path = dir.join("app-ui.toml");
        let mut cfg = AppUiConfig {
            sidebar_open: false,
            inspector_open: true,
            mini_visible: false,
            mini_x: 1.5,
            mini_y: -0.2,
            last_mode: String::from("code"),
            studio_submode: String::from("video"),
            theme: String::from("nord"),
            transcript_density: String::from("verbose"),
            routing_policy: String::from("local"),
        };
        save_to_path(&path, &cfg).unwrap();
        cfg.sanitize();
        let loaded = load_from_path(&path);
        assert_eq!(loaded, cfg);
        assert!((loaded.mini_x - 1.0).abs() < f64::EPSILON);
        assert!((loaded.mini_y - 0.0).abs() < f64::EPSILON);

        #[cfg(unix)]
        {
            use std::os::unix::fs::PermissionsExt;
            let mode = fs::metadata(&path).unwrap().permissions().mode() & 0o777;
            assert_eq!(mode, 0o600);
        }
        let _ = fs::remove_dir_all(dir);
    }

    #[test]
    fn corrupt_toml_falls_back_to_defaults() {
        let dir = temp_dir("corrupt");
        let path = dir.join("app-ui.toml");
        fs::write(&path, "not valid toml = = = [").unwrap();
        assert_eq!(load_from_path(&path), AppUiConfig::default());
        let _ = fs::remove_dir_all(dir);
    }
}

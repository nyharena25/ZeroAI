//! Read-only system status, core socket probe, workspace/persona discovery, and optional
//! private-layer mini-body lookup.
//!
//! `zeroai-app` never calls NVML or wakes the RTX 4060 dGPU (`OS-40`).

use std::fs;
use std::path::{Path, PathBuf};

/// Default path of the `zeroos-health` status file (`OS-89`, `OS-124`).
pub const HEALTH_JSON_PATH: &str = "/run/zeroos/health.json";

/// Default path of the `zeroai-core` session socket (`AG-74`).
pub const SESSION_SOCK_PATH: &str = "/run/zeroai/session.sock";

/// Default path of the optional private-layer mini-mode sprite directory (`AG-71`).
pub const PRIVATE_MINI_DIR: &str = "/usr/share/zeroai/avatar/mini";

/// Resolves the per-user mini-mode sprite directory, `$XDG_DATA_HOME/zeroai/avatar/mini`
/// (or `~/.local/share/zeroai/avatar/mini`), used before the private layer is installed.
#[must_use]
pub fn user_mini_dir() -> Option<PathBuf> {
    if let Ok(xdg) = std::env::var("XDG_DATA_HOME")
        && !xdg.trim().is_empty()
    {
        return Some(
            PathBuf::from(xdg)
                .join("zeroai")
                .join("avatar")
                .join("mini"),
        );
    }
    std::env::var_os("HOME").map(|home| {
        PathBuf::from(home)
            .join(".local")
            .join("share")
            .join("zeroai")
            .join("avatar")
            .join("mini")
    })
}

/// Maps the desktop colour scheme name to one of the app's themes (`carbon` when unknown).
#[must_use]
pub fn theme_for_scheme(scheme: &str) -> &'static str {
    let s = scheme.to_ascii_lowercase();
    if s.contains("light") {
        "light"
    } else if s.contains("nord") {
        "nord"
    } else if s.contains("violet") {
        "violet"
    } else {
        "carbon"
    }
}

/// Reads the desktop colour scheme from `kdeglobals` (`[General] ColorScheme=`, then the
/// look-and-feel defaults in `kdedefaults/kdeglobals`) and returns
/// the matching app theme; `carbon` when the file or key is missing.
#[must_use]
pub fn read_desktop_theme() -> &'static str {
    let dir = std::env::var_os("XDG_CONFIG_HOME")
        .filter(|v| !v.is_empty())
        .map(PathBuf::from)
        .or_else(|| std::env::var_os("HOME").map(|h| PathBuf::from(h).join(".config")));
    let Some(dir) = dir else {
        return "carbon";
    };
    // The owner's own file first, then the look-and-feel defaults Plasma writes beside it.
    for file in [
        dir.join("kdeglobals"),
        dir.join("kdedefaults").join("kdeglobals"),
    ] {
        let Ok(raw) = fs::read_to_string(file) else {
            continue;
        };
        let mut in_general = false;
        for line in raw.lines() {
            let line = line.trim();
            if line.starts_with('[') {
                in_general = line == "[General]";
            } else if in_general && let Some(value) = line.strip_prefix("ColorScheme=") {
                return theme_for_scheme(value.trim());
            }
        }
    }
    "carbon"
}

/// Returns the owner's display name: the first field of their passwd GECOS entry, or `$USER`.
#[must_use]
pub fn read_display_name() -> String {
    let user = std::env::var("USER").unwrap_or_default();
    if let Ok(passwd) = fs::read_to_string("/etc/passwd") {
        for line in passwd.lines() {
            let mut fields = line.split(':');
            if fields.next() == Some(user.as_str()) {
                let gecos = fields.nth(3).unwrap_or("");
                let name = gecos.split(',').next().unwrap_or("").trim();
                if !name.is_empty() {
                    return String::from(name);
                }
            }
        }
    }
    if user.is_empty() {
        String::from("Owner")
    } else {
        user
    }
}

/// Returns true when `program` is an executable file in one of the `$PATH` directories.
#[must_use]
pub fn is_on_path(program: &str) -> bool {
    let Some(path) = std::env::var_os("PATH") else {
        return false;
    };
    std::env::split_paths(&path).any(|dir| dir.join(program).is_file())
}

/// Maximum size allowed when reading `/run/zeroos/health.json` (256 KiB).
const MAX_HEALTH_BYTES: u64 = 256 * 1024;

/// Maximum size allowed when reading `.git/HEAD` (4 KiB).
const MAX_HEAD_BYTES: u64 = 4096;

/// Passive snapshot of OS and companion asset availability.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SystemSnapshot {
    /// Whether `/run/zeroai/session.sock` is present (and not forced standalone).
    pub core_connected: bool,
    /// Human-readable core connection status string.
    pub core_status_text: String,
    /// Passive GPU readout (never calls NVML).
    pub gpu_status_text: String,
    /// Summary string parsed from `/run/zeroos/health.json`, or `"No report yet"`.
    pub health_summary_text: String,
    /// Whether private-layer chibi frames were found at runtime (`AG-71`).
    pub has_private_mini_art: bool,
    /// File URL (`file:///...`) to the neutral chibi frame when present, empty otherwise.
    pub mini_frame_path: String,
    /// Active workspace folder name read passively from CWD.
    pub workspace_name: String,
    /// Active git branch read passively from `.git/HEAD` (no subprocesses).
    pub git_branch: String,
    /// Read-only persona history summary from `$XDG_STATE_HOME/zeroai/persona-history/` (`AG-172`).
    pub persona_history_summary: String,
    /// Per-session unlock request ID shown for polkit verification (`AG-262`).
    pub unlock_request_id: String,
}

/// Probes `/run/zeroai/session.sock` without blocking or modifying it.
#[must_use]
pub fn probe_core_socket(path: &Path) -> bool {
    fs::metadata(path).is_ok()
}

/// Reads `/run/zeroos/health.json` (capped at 256 KiB) and formats a concise summary.
#[must_use]
pub fn read_health_summary(path: &Path) -> String {
    let Ok(meta) = fs::metadata(path) else {
        return String::from("No report yet");
    };
    if meta.len() > MAX_HEALTH_BYTES {
        return String::from("Health file too large");
    }
    let Ok(raw) = fs::read_to_string(path) else {
        return String::from("No report yet");
    };
    let Ok(json) = serde_json::from_str::<serde_json::Value>(&raw) else {
        return String::from("Health format invalid");
    };
    if let Some(status) = json.get("status").and_then(|v| v.as_str()) {
        return status.to_string();
    }
    if let Some(ok) = json.get("ok").and_then(|v| v.as_bool()) {
        return if ok {
            String::from("OK")
        } else {
            String::from("Attention")
        };
    }
    String::from("Loaded")
}

/// Reads the workspace directory name and git branch passively from `.git/HEAD`.
#[must_use]
pub fn read_workspace_and_branch(start: &Path) -> (String, String) {
    let default_name = start
        .file_name()
        .and_then(|s| s.to_str())
        .filter(|s| !s.is_empty())
        .map_or_else(|| String::from("zeroos"), String::from);

    let mut cur = Some(start);
    while let Some(dir) = cur {
        let head = dir.join(".git").join("HEAD");
        if let Ok(meta) = fs::metadata(&head)
            && meta.is_file()
            && meta.len() <= MAX_HEAD_BYTES
            && let Ok(content) = fs::read_to_string(&head)
        {
            let repo_name = dir
                .file_name()
                .and_then(|s| s.to_str())
                .filter(|s| !s.is_empty())
                .map_or_else(|| default_name.clone(), String::from);
            let trimmed = content.trim();
            let branch = trimmed
                .strip_prefix("ref: refs/heads/")
                .or_else(|| trimmed.strip_prefix("ref: "))
                .map_or_else(|| trimmed.chars().take(8).collect::<String>(), String::from);
            return (
                repo_name,
                if branch.is_empty() {
                    String::from("—")
                } else {
                    branch
                },
            );
        }
        cur = dir.parent();
    }
    (default_name, String::from("—"))
}

/// Resolves `$XDG_STATE_HOME/zeroai/persona-history` (or `~/.local/state/zeroai/persona-history`).
#[must_use]
pub fn default_persona_history_dir() -> Option<PathBuf> {
    if let Ok(xdg) = std::env::var("XDG_STATE_HOME")
        && !xdg.trim().is_empty()
    {
        return Some(PathBuf::from(xdg).join("zeroai").join("persona-history"));
    }
    std::env::var_os("HOME").map(|home| {
        PathBuf::from(home)
            .join(".local")
            .join("state")
            .join("zeroai")
            .join("persona-history")
    })
}

/// Summarizes saved persona versions in `dir` read-only (`AG-172`).
#[must_use]
pub fn read_persona_history_summary(dir: &Path) -> String {
    let Ok(entries) = fs::read_dir(dir) else {
        return String::from("Not connected yet");
    };
    let count = entries
        .filter_map(Result::ok)
        .filter(|e| e.path().is_file())
        .count();
    match count {
        0 => String::from("Not connected yet"),
        1 => String::from("1 saved version"),
        n => format!("{n} saved versions"),
    }
}

/// Finds an optional neutral chibi frame inside `dir` (`/usr/share/zeroai/avatar/mini/`).
///
/// Returns `None` when the private layer is not installed (`V-ZA03`), allowing the UI to
/// fall back to its built-in geometric ZeroOS emblem.
#[must_use]
pub fn find_private_mini_frame(dir: &Path) -> Option<PathBuf> {
    for candidate in [
        "mini_neutral_mouth_closed.png",
        "neutral.png",
        "01_neutral.png",
        "bust_neutral.png",
    ] {
        let p = dir.join(candidate);
        if p.is_file() {
            return Some(p);
        }
    }
    let Ok(entries) = fs::read_dir(dir) else {
        return None;
    };
    let mut paths: Vec<PathBuf> = entries
        .filter_map(Result::ok)
        .map(|e| e.path())
        .filter(|p| {
            p.is_file()
                && p.extension()
                    .and_then(|ext| ext.to_str())
                    .is_some_and(|ext| matches!(ext.to_ascii_lowercase().as_str(), "png" | "webp"))
        })
        .collect();
    paths.sort();
    paths.into_iter().next()
}

/// Collects a passive snapshot for the Context Inspector and Mini-Body widget.
#[must_use]
pub fn collect_snapshot(standalone: bool) -> SystemSnapshot {
    let socket_present = !standalone && probe_core_socket(Path::new(SESSION_SOCK_PATH));
    let core_status_text = if standalone {
        String::from("Not running (standalone)")
    } else if socket_present {
        String::from("Socket found")
    } else {
        String::from("Not running")
    };
    let health_summary_text = read_health_summary(Path::new(HEALTH_JSON_PATH));
    let (workspace_name, git_branch) = std::env::current_dir()
        .map(|cwd| read_workspace_and_branch(&cwd))
        .unwrap_or_else(|_| (String::from("zeroos"), String::from("—")));
    let persona_history_summary = default_persona_history_dir().as_deref().map_or_else(
        || String::from("Not connected yet"),
        read_persona_history_summary,
    );
    let mini_frame = find_private_mini_frame(Path::new(PRIVATE_MINI_DIR))
        .or_else(|| user_mini_dir().as_deref().and_then(find_private_mini_frame));
    let (has_private_mini_art, mini_frame_path) = match mini_frame {
        Some(path) => (true, format!("file://{}", path.display())),
        None => (false, String::new()),
    };
    let unlock_request_id = format!("app-{:04x}", std::process::id() & 0xffff);

    SystemSnapshot {
        core_connected: false,
        core_status_text,
        gpu_status_text: String::from("Not connected yet (passive)"),
        health_summary_text,
        has_private_mini_art,
        mini_frame_path,
        workspace_name,
        git_branch,
        persona_history_summary,
        unlock_request_id,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::{SystemTime, UNIX_EPOCH};

    fn temp_dir(label: &str) -> PathBuf {
        let nanos = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map_or(0, |d| d.as_nanos());
        let dir = std::env::temp_dir().join(format!("zeroai-health-test-{label}-{nanos}"));
        fs::create_dir_all(&dir).unwrap();
        dir
    }

    #[test]
    fn reads_valid_and_missing_health_json() {
        let dir = temp_dir("health");
        let missing = dir.join("missing.json");
        assert_eq!(read_health_summary(&missing), "No report yet");

        let ok_file = dir.join("health.json");
        fs::write(&ok_file, r#"{"status":"ok"}"#).unwrap();
        assert_eq!(read_health_summary(&ok_file), "ok");
        let _ = fs::remove_dir_all(dir);
    }

    #[test]
    fn finds_mini_frame_only_when_present() {
        let dir = temp_dir("mini");
        assert!(find_private_mini_frame(&dir).is_none());
        let frame = dir.join("neutral.png");
        fs::write(&frame, b"png").unwrap();
        assert_eq!(find_private_mini_frame(&dir), Some(frame));
        let _ = fs::remove_dir_all(dir);
    }

    #[test]
    fn reads_workspace_branch_and_persona_history() {
        let dir = temp_dir("git");
        let git_dir = dir.join(".git");
        let sub = dir.join("sub");
        fs::create_dir_all(&git_dir).unwrap();
        fs::create_dir_all(&sub).unwrap();
        fs::write(git_dir.join("HEAD"), "ref: refs/heads/agent/zeroai-app\n").unwrap();

        let (name, branch) = read_workspace_and_branch(&sub);
        assert!(name.starts_with("zeroai-health-test-git-"));
        assert_eq!(branch, "agent/zeroai-app");

        let ph = dir.join("persona-history");
        assert_eq!(read_persona_history_summary(&ph), "Not connected yet");
        fs::create_dir_all(&ph).unwrap();
        fs::write(ph.join("v1.toml"), "version = 1").unwrap();
        assert_eq!(read_persona_history_summary(&ph), "1 saved version");
        fs::write(ph.join("v2.toml"), "version = 2").unwrap();
        assert_eq!(read_persona_history_summary(&ph), "2 saved versions");

        let _ = fs::remove_dir_all(dir);
    }
}

//! Single instance of `zeroai-app` (version 2): the app is a resident desktop surface, so a
//! second launch (status bar pill, `Meta+6`, the desktop file) does not open a new window.
//! It sends one line to the running instance over a Unix socket in `$XDG_RUNTIME_DIR`
//! (`zeroai-app.sock`, mode 0600 by the directory's own permissions) and exits.
//!
//! Commands, one per line: `toggle [mode]` (show, or hide when already shown) and
//! `show <mode>`, and `open <absolute path>`. Unknown lines are ignored. Nothing else is read from the socket.

use std::io::{BufRead, BufReader, Read, Write};
use std::os::unix::net::{UnixListener, UnixStream};
use std::path::PathBuf;
use std::time::Duration;

/// Longest command line accepted from the socket, in bytes.
const MAX_LINE: usize = 4096;

/// A request from a second launch.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Request {
    /// Show the surface, or hide it when it is already shown; optionally in a mode.
    Toggle(Option<String>),
    /// Show the surface in a mode.
    Show(String),
    /// Show the surface and open a local file (absolute path) as an artifact.
    Open(String),
}

/// Parses one command line; `None` for anything unknown.
#[must_use]
pub fn parse_request(line: &str) -> Option<Request> {
    if let Some(path) = line.strip_prefix("open ") {
        return path
            .starts_with('/')
            .then(|| Request::Open(String::from(path)));
    }
    let mut parts = line.split_whitespace();
    let verb = parts.next()?;
    let mode = parts
        .next()
        .filter(|m| crate::cli::AppMode::parse(m).is_some())
        .map(String::from);
    match verb {
        "toggle" => Some(Request::Toggle(mode)),
        "show" => mode.map(Request::Show),
        _ => None,
    }
}

/// Path of the instance socket, or `None` without `$XDG_RUNTIME_DIR`.
#[must_use]
pub fn socket_path() -> Option<PathBuf> {
    std::env::var_os("XDG_RUNTIME_DIR")
        .filter(|v| !v.is_empty())
        .map(|dir| PathBuf::from(dir).join("zeroai-app.sock"))
}

/// Sends `line` to a running instance. Returns true when one received it.
#[must_use]
pub fn forward(line: &str) -> bool {
    let Some(path) = socket_path() else {
        return false;
    };
    let Ok(mut stream) = UnixStream::connect(&path) else {
        return false;
    };
    let _ = stream.set_write_timeout(Some(Duration::from_secs(2)));
    stream.write_all(format!("{line}\n").as_bytes()).is_ok()
}

/// Binds the instance socket (removing a stale one) and calls `on_request` for every valid
/// command, on a background thread. Returns false when the socket could not be bound.
pub fn listen<F>(on_request: F) -> bool
where
    F: Fn(Request) + Send + 'static,
{
    let Some(path) = socket_path() else {
        return false;
    };
    // A socket nobody answers on is left over from a crash.
    if path.exists() && UnixStream::connect(&path).is_err() {
        let _ = std::fs::remove_file(&path);
    }
    let Ok(listener) = UnixListener::bind(&path) else {
        return false;
    };
    std::thread::spawn(move || {
        for stream in listener.incoming().flatten() {
            let _ = stream.set_read_timeout(Some(Duration::from_secs(2)));
            let mut line = String::new();
            let mut reader = BufReader::new(stream).take(MAX_LINE as u64);
            if reader.read_line(&mut line).is_ok()
                && let Some(request) = parse_request(line.trim())
            {
                on_request(request);
            }
        }
    });
    true
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_known_requests_only() {
        assert_eq!(parse_request("toggle"), Some(Request::Toggle(None)));
        assert_eq!(
            parse_request("toggle code"),
            Some(Request::Toggle(Some(String::from("code"))))
        );
        assert_eq!(
            parse_request("show studio"),
            Some(Request::Show(String::from("studio")))
        );
        assert_eq!(parse_request("show"), None);
        assert_eq!(
            parse_request("toggle nonsense"),
            Some(Request::Toggle(None))
        );
        assert_eq!(parse_request("rm -rf /"), None);
        assert_eq!(
            parse_request("open /tmp/a b.md"),
            Some(Request::Open(String::from("/tmp/a b.md")))
        );
        assert_eq!(parse_request("open relative.md"), None);
    }
}

//! Command-line argument parser for `zeroai-app`.

/// Top-bar workspace modes supported by `zeroai-app`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AppMode {
    /// Conversation mode (`chat`).
    Chat,
    /// Coding workspace mode (`code`).
    Code,
    /// Creative studio mode (`studio`).
    Studio,
    /// Isolated microVM browser mode (`browser`).
    Browser,
    /// French/English voice mode (`talk`).
    Talk,
}

impl AppMode {
    /// Returns the canonical lowercase identifier for the mode.
    #[must_use]
    pub const fn as_str(self) -> &'static str {
        match self {
            Self::Chat => "chat",
            Self::Code => "code",
            Self::Studio => "studio",
            Self::Browser => "browser",
            Self::Talk => "talk",
        }
    }

    /// Parses a mode string, returning `None` if unknown.
    #[must_use]
    pub fn parse(value: &str) -> Option<Self> {
        match value.trim().to_ascii_lowercase().as_str() {
            "chat" => Some(Self::Chat),
            "code" => Some(Self::Code),
            "studio" => Some(Self::Studio),
            "browser" => Some(Self::Browser),
            "talk" => Some(Self::Talk),
            _ => None,
        }
    }
}

/// Parsed command-line options for `zeroai-app`.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct CliOptions {
    /// Optional initial mode requested via `--mode`.
    pub mode: Option<AppMode>,
    /// Launch as a normal window instead of full screen (`--windowed`).
    pub windowed: bool,
    /// Force standalone UI-only mode without probing `session.sock` (`--standalone`).
    pub standalone: bool,
    /// A local file to open as an artifact (`--open <path>`), made absolute.
    pub open: Option<String>,
    /// Print CLI usage and exit 0 (`--help` / `-h`).
    pub show_help: bool,
}

/// Returns the `--help` usage text for `zeroai-app`.
#[must_use]
pub const fn help_text() -> &'static str {
    "Usage: zeroai-app [OPTIONS]\n\
     \n\
     Options:\n\
       --mode <chat|code|studio|browser|talk>  Start in the given workspace mode\n\
       --open <file>                           Open a local file as an artifact beside the chat\n\
       --windowed                              Open in a normal window for development\n\
       --standalone                            Do not attempt to connect to zeroai-core\n\
       -h, --help                              Show this help message and exit\n"
}

/// Parses command-line arguments (excluding `argv[0]`).
///
/// # Errors
///
/// Returns an explanatory message if an unknown flag is passed or `--mode` has an invalid
/// or missing value.
pub fn parse_args<I, S>(args: I) -> Result<CliOptions, String>
where
    I: IntoIterator<Item = S>,
    S: AsRef<str>,
{
    let mut opts = CliOptions::default();
    let mut iter = args.into_iter();
    while let Some(raw) = iter.next() {
        let arg = raw.as_ref();
        match arg {
            "-h" | "--help" => {
                opts.show_help = true;
                return Ok(opts);
            }
            "--windowed" => opts.windowed = true,
            "--open" => {
                let val = iter
                    .next()
                    .ok_or_else(|| String::from("--open requires a file path"))?;
                let path = std::path::Path::new(val.as_ref());
                let abs = if path.is_absolute() {
                    path.to_path_buf()
                } else {
                    std::env::current_dir()
                        .map_err(|e| format!("--open: {e}"))?
                        .join(path)
                };
                opts.open = Some(abs.display().to_string());
            }
            "--standalone" => opts.standalone = true,
            "--mode" => {
                let val = iter.next().ok_or_else(|| {
                    String::from("--mode requires a value (chat|code|studio|browser|talk)")
                })?;
                let parsed = AppMode::parse(val.as_ref()).ok_or_else(|| {
                    format!(
                        "invalid --mode '{}'; expected chat, code, studio, browser, or talk",
                        val.as_ref()
                    )
                })?;
                opts.mode = Some(parsed);
            }
            other if other.starts_with("--mode=") => {
                let val = &other["--mode=".len()..];
                let parsed = AppMode::parse(val).ok_or_else(|| {
                    format!("invalid --mode '{val}'; expected chat, code, studio, browser, or talk")
                })?;
                opts.mode = Some(parsed);
            }
            other => return Err(format!("unknown option '{other}'\n\n{}", help_text())),
        }
    }
    Ok(opts)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_valid_options() {
        let opts = parse_args(["--mode", "studio", "--windowed", "--standalone"]).unwrap();
        assert_eq!(opts.mode, Some(AppMode::Studio));
        assert!(opts.windowed);
        assert!(opts.standalone);
        assert!(!opts.show_help);
    }

    #[test]
    fn parses_equals_mode_and_help() {
        let opts = parse_args(["--mode=talk"]).unwrap();
        assert_eq!(opts.mode, Some(AppMode::Talk));

        let help = parse_args(["--help"]).unwrap();
        assert!(help.show_help);
    }

    #[test]
    fn rejects_invalid_mode_and_unknown_flag() {
        assert!(parse_args(["--mode", "invalid"]).is_err());
        assert!(parse_args(["--mode"]).is_err());
        assert!(parse_args(["--bogus"]).is_err());
    }
}

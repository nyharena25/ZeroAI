//! `cxx-qt` bridge exposing `ZeroAiAppController` to the `org.zeroos.zeroai.app` QML UI.

use crate::cli::{AppMode, CliOptions};
use crate::config::{AppUiConfig, default_config_path, load_from_path, save_to_path};
use crate::health::{collect_snapshot, is_on_path, read_desktop_theme, read_display_name};
use crate::instance::Request;
use cxx_qt::CxxQtType;
use cxx_qt::Threading;
use cxx_qt_lib::QString;
use std::path::PathBuf;
use std::pin::Pin;
use std::process::{Command, Stdio};
use std::sync::OnceLock;

static STARTUP_OPTIONS: OnceLock<CliOptions> = OnceLock::new();

/// Records parsed CLI options before QML instantiates [`qobject::ZeroAiAppController`].
pub fn set_startup_options(opts: CliOptions) {
    let _ = STARTUP_OPTIONS.set(opts);
}

/// `cxx-qt` FFI bridge module for [`ZeroAiAppController`](qobject::ZeroAiAppController).
#[cxx_qt::bridge]
pub mod qobject {
    unsafe extern "C++" {
        include!("cxx-qt-lib/qstring.h");
        /// Qt UTF-16 string type.
        type QString = cxx_qt_lib::QString;
    }

    extern "RustQt" {
        /// Controller QObject binding `zeroai-app`'s UI state to QML.
        #[qobject]
        #[qml_element]
        #[qproperty(QString, active_mode)]
        #[qproperty(QString, active_sidebar_view)]
        #[qproperty(QString, active_studio_submode)]
        #[qproperty(QString, theme_id)]
        #[qproperty(QString, transcript_density)]
        #[qproperty(QString, routing_policy)]
        #[qproperty(bool, sidebar_open)]
        #[qproperty(bool, inspector_open)]
        #[qproperty(bool, mini_visible)]
        #[qproperty(bool, incognito_active)]
        #[qproperty(f64, mini_x)]
        #[qproperty(f64, mini_y)]
        #[qproperty(bool, core_connected)]
        #[qproperty(QString, core_status_text)]
        #[qproperty(bool, history_unlocked)]
        #[qproperty(bool, emergency_stopped)]
        #[qproperty(QString, task_state_text)]
        #[qproperty(QString, unlock_request_id)]
        #[qproperty(QString, gpu_status_text)]
        #[qproperty(QString, health_summary_text)]
        #[qproperty(QString, workspace_name)]
        #[qproperty(QString, git_branch)]
        #[qproperty(QString, persona_history_summary)]
        #[qproperty(QString, mini_frame_path)]
        #[qproperty(bool, has_private_mini_art)]
        #[qproperty(bool, windowed_mode)]
        #[qproperty(QString, composer_notice)]
        #[qproperty(QString, attached_paths)]
        #[qproperty(QString, conversation_filter)]
        #[qproperty(QString, display_name)]
        #[qproperty(QString, installed_apps)]
        #[qproperty(QString, theme_choice)]
        #[qproperty(bool, surface_shown)]
        #[qproperty(QString, pending_open)]
        type ZeroAiAppController = super::ZeroAiAppControllerRust;

        /// Switches the active top-bar mode (`chat`, `code`, `studio`, `browser`, `talk`).
        #[qinvokable]
        fn set_mode(self: Pin<&mut ZeroAiAppController>, mode: QString);

        /// Switches the active sidebar sub-view (`""`, `projects`, `artifacts`, `tools`, `memory`, `settings`).
        #[qinvokable]
        fn set_sidebar_view(self: Pin<&mut ZeroAiAppController>, view: QString);

        /// Switches the active Studio sub-mode (`artifact`, `image`, `video`, `sound`, `apps`).
        #[qinvokable]
        fn set_studio_submode(self: Pin<&mut ZeroAiAppController>, submode: QString);

        /// Selects the theme: `auto` (follow the desktop) or `carbon`, `light`, `nord`, `violet`.
        #[qinvokable]
        fn set_theme(self: Pin<&mut ZeroAiAppController>, theme: QString);

        /// Cycles through follow-desktop and the four ZeroOS themes.
        #[qinvokable]
        fn cycle_theme(self: Pin<&mut ZeroAiAppController>);

        /// Sets the transcript density (`summary`, `normal`, `verbose`).
        #[qinvokable]
        fn select_transcript_density(self: Pin<&mut ZeroAiAppController>, density: QString);

        /// Sets the model routing policy (`auto`, `local`, `cloud_fallback`).
        #[qinvokable]
        fn select_routing_policy(self: Pin<&mut ZeroAiAppController>, policy: QString);

        /// Toggles the left sidebar open or collapsed.
        #[qinvokable]
        fn toggle_sidebar(self: Pin<&mut ZeroAiAppController>);

        /// Toggles the right Context Inspector open or collapsed.
        #[qinvokable]
        fn toggle_inspector(self: Pin<&mut ZeroAiAppController>);

        /// Toggles the draggable chibi Mini-Body widget visibility.
        #[qinvokable]
        fn toggle_mini_visible(self: Pin<&mut ZeroAiAppController>);

        /// Persists a normalized `(x, y)` Mini-Body position inside `0.0..=1.0`.
        #[qinvokable]
        fn set_mini_position(self: Pin<&mut ZeroAiAppController>, x: f64, y: f64);

        /// Resets the Mini-Body widget to its default bottom-right corner.
        #[qinvokable]
        fn reset_mini_position(self: Pin<&mut ZeroAiAppController>);

        /// Adds a local file path reference for the next composer message (`AG-270`).
        #[qinvokable]
        fn add_attachment(self: Pin<&mut ZeroAiAppController>, path: QString);

        /// Removes one attached file path reference.
        #[qinvokable]
        fn remove_attachment(self: Pin<&mut ZeroAiAppController>, path: QString);

        /// Clears all attached file path references.
        #[qinvokable]
        fn clear_attachments(self: Pin<&mut ZeroAiAppController>);

        /// Updates the sidebar conversation search filter string.
        #[qinvokable]
        fn filter_conversations(self: Pin<&mut ZeroAiAppController>, query: QString);

        /// Handles composer submission and slash commands in standalone mode.
        #[qinvokable]
        fn submit_composer(self: Pin<&mut ZeroAiAppController>, text: QString, steer: bool);

        /// Handles task lifecycle actions (`interrupt`, `resume`, `cancel`, `undo`).
        #[qinvokable]
        fn request_task_action(self: Pin<&mut ZeroAiAppController>, action: QString);

        /// Triggers or displays Emergency Stop status (`SR-33`).
        #[qinvokable]
        fn trigger_emergency_stop(self: Pin<&mut ZeroAiAppController>);

        /// Displays the polkit history-unlock requirement (`AG-262`) with `request_id`.
        #[qinvokable]
        fn request_unlock(self: Pin<&mut ZeroAiAppController>);

        /// Returns to the empty Chat welcome state (`incognito` marks post-v1 private mode).
        #[qinvokable]
        fn start_new_chat(self: Pin<&mut ZeroAiAppController>, incognito: bool);

        /// Re-reads `/run/zeroos/health.json`, workspace git HEAD, socket, and mini art.
        #[qinvokable]
        fn refresh_status(self: Pin<&mut ZeroAiAppController>);

        /// Opens an allowlisted companion desktop application by key (see `COMPANION_APPS`).
        #[qinvokable]
        fn launch_external_app(self: Pin<&mut ZeroAiAppController>, app_key: QString);

        /// Clears the inline notice banner.
        #[qinvokable]
        fn dismiss_notice(self: Pin<&mut ZeroAiAppController>);

        /// Re-reads the desktop colour scheme when the theme follows the desktop.
        #[qinvokable]
        fn refresh_desktop_theme(self: Pin<&mut ZeroAiAppController>);

        /// Starts listening for second launches (toggle and show requests); call once.
        #[qinvokable]
        fn start_instance_listener(self: Pin<&mut ZeroAiAppController>);

        /// Hides the surface (Space switched, or toggled off); the app keeps running.
        #[qinvokable]
        fn hide_surface(self: Pin<&mut ZeroAiAppController>);

        /// Reads a local text file for the artifact panel: at most 1 MiB, UTF-8 only; returns
        /// an empty string when it cannot be read.
        #[qinvokable]
        fn read_text_file(self: &ZeroAiAppController, url: QString) -> QString;
    }

    impl cxx_qt::Threading for ZeroAiAppController {}
}

/// Rust backing state for [`qobject::ZeroAiAppController`].
pub struct ZeroAiAppControllerRust {
    active_mode: QString,
    active_sidebar_view: QString,
    active_studio_submode: QString,
    theme_id: QString,
    transcript_density: QString,
    routing_policy: QString,
    sidebar_open: bool,
    inspector_open: bool,
    mini_visible: bool,
    incognito_active: bool,
    mini_x: f64,
    mini_y: f64,
    core_connected: bool,
    core_status_text: QString,
    history_unlocked: bool,
    emergency_stopped: bool,
    task_state_text: QString,
    unlock_request_id: QString,
    gpu_status_text: QString,
    health_summary_text: QString,
    workspace_name: QString,
    git_branch: QString,
    persona_history_summary: QString,
    mini_frame_path: QString,
    has_private_mini_art: bool,
    windowed_mode: bool,
    composer_notice: QString,
    attached_paths: QString,
    conversation_filter: QString,
    display_name: QString,
    installed_apps: QString,
    theme_choice: QString,
    surface_shown: bool,
    pending_open: QString,
    standalone: bool,
    config_path: Option<PathBuf>,
    config: AppUiConfig,
}

impl Default for ZeroAiAppControllerRust {
    fn default() -> Self {
        let opts = STARTUP_OPTIONS.get().cloned().unwrap_or_default();
        let config_path = default_config_path();
        let mut cfg = config_path
            .as_deref()
            .map_or_else(AppUiConfig::default, load_from_path);
        if let Some(mode) = opts.mode {
            cfg.last_mode = String::from(mode.as_str());
        }
        cfg.sanitize();
        let snap = collect_snapshot(opts.standalone);

        Self {
            active_mode: QString::from(&cfg.last_mode),
            active_sidebar_view: QString::from(""),
            active_studio_submode: QString::from(&cfg.studio_submode),
            theme_id: QString::from(resolve_theme(&cfg.theme)),
            transcript_density: QString::from(&cfg.transcript_density),
            routing_policy: QString::from(&cfg.routing_policy),
            sidebar_open: cfg.sidebar_open,
            inspector_open: cfg.inspector_open,
            mini_visible: cfg.mini_visible,
            incognito_active: false,
            mini_x: cfg.mini_x,
            mini_y: cfg.mini_y,
            core_connected: snap.core_connected,
            core_status_text: QString::from(&snap.core_status_text),
            history_unlocked: false,
            emergency_stopped: false,
            task_state_text: QString::from("Idle"),
            unlock_request_id: QString::from(&snap.unlock_request_id),
            gpu_status_text: QString::from(&snap.gpu_status_text),
            health_summary_text: QString::from(&snap.health_summary_text),
            workspace_name: QString::from(&snap.workspace_name),
            git_branch: QString::from(&snap.git_branch),
            persona_history_summary: QString::from(&snap.persona_history_summary),
            mini_frame_path: QString::from(&snap.mini_frame_path),
            has_private_mini_art: snap.has_private_mini_art,
            windowed_mode: opts.windowed,
            composer_notice: QString::from(""),
            attached_paths: QString::from(""),
            conversation_filter: QString::from(""),
            display_name: QString::from(&read_display_name()),
            installed_apps: QString::from(&installed_apps_csv()),
            theme_choice: QString::from(&cfg.theme),
            surface_shown: true,
            pending_open: QString::from(
                &opts
                    .open
                    .clone()
                    .map(|p| format!("file://{p}"))
                    .unwrap_or_default(),
            ),
            standalone: opts.standalone,
            config_path,
            config: cfg,
        }
    }
}

/// Companion applications the app may open: key, program name, and what it is called in messages.
const COMPANION_APPS: &[(&str, &str, &str)] = &[
    ("code", "code", "VS Code"),
    ("konsole", "konsole", "Konsole"),
    ("dolphin", "dolphin", "Dolphin"),
    ("firefox", "firefox", "Firefox"),
    ("onlyoffice", "onlyoffice-desktopeditors", "ONLYOFFICE"),
    ("artcraft", "artcraft", "Artcraft"),
];

/// Returns the palette for a theme choice: the desktop's when `auto`.
fn resolve_theme(choice: &str) -> &str {
    if choice == "auto" {
        read_desktop_theme()
    } else {
        choice
    }
}

/// Comma-separated keys of the companion applications found on `$PATH`.
fn installed_apps_csv() -> String {
    COMPANION_APPS
        .iter()
        .filter(|(_, program, _)| is_on_path(program))
        .map(|(key, _, _)| *key)
        .collect::<Vec<_>>()
        .join(",")
}

impl qobject::ZeroAiAppController {
    fn persist(self: Pin<&mut Self>) {
        let path = self.config_path.clone();
        if let Some(p) = path {
            let mut cfg = self.config.clone();
            cfg.sanitize();
            if let Err(err) = save_to_path(&p, &cfg) {
                eprintln!("zeroai-app: failed to save {}: {err}", p.display());
            }
        }
    }

    /// Switches the active top-bar mode (`chat`, `code`, `studio`, `browser`, `talk`).
    pub fn set_mode(mut self: Pin<&mut Self>, mode: QString) {
        let raw = mode.to_string();
        if let Some(parsed) = AppMode::parse(&raw) {
            let norm = parsed.as_str();
            self.as_mut().rust_mut().config.last_mode = String::from(norm);
            self.as_mut().set_active_mode(QString::from(norm));
            self.as_mut().set_active_sidebar_view(QString::from(""));
            self.persist();
        }
    }

    /// Switches the active sidebar sub-view (`""`, `projects`, `artifacts`, `tools`, `memory`, `settings`).
    pub fn set_sidebar_view(mut self: Pin<&mut Self>, view: QString) {
        let norm = match view.to_string().trim().to_ascii_lowercase().as_str() {
            "projects" => "projects",
            "artifacts" => "artifacts",
            "tools" => "tools",
            "memory" => "memory",
            "settings" => "settings",
            _ => "",
        };
        self.as_mut().set_active_sidebar_view(QString::from(norm));
    }

    /// Switches the active Studio sub-mode (`artifact`, `image`, `video`, `sound`, `apps`).
    pub fn set_studio_submode(mut self: Pin<&mut Self>, submode: QString) {
        let raw = submode.to_string().trim().to_ascii_lowercase();
        let norm = match raw.as_str() {
            "artifact" | "image" | "video" | "sound" | "apps" => raw.as_str(),
            _ => "artifact",
        };
        self.as_mut().rust_mut().config.studio_submode = String::from(norm);
        self.as_mut().set_active_studio_submode(QString::from(norm));
        self.as_mut().set_active_mode(QString::from("studio"));
        self.as_mut().set_active_sidebar_view(QString::from(""));
        self.persist();
    }

    /// Selects the theme: `auto` (follow the desktop) or `carbon`, `light`, `nord`, `violet`.
    pub fn set_theme(mut self: Pin<&mut Self>, theme: QString) {
        let raw = theme.to_string().trim().to_ascii_lowercase();
        let norm = match raw.as_str() {
            "auto" | "carbon" | "light" | "nord" | "violet" => raw.as_str(),
            _ => "auto",
        };
        self.as_mut().rust_mut().config.theme = String::from(norm);
        self.as_mut().set_theme_choice(QString::from(norm));
        self.as_mut()
            .set_theme_id(QString::from(resolve_theme(norm)));
        self.persist();
    }

    /// Cycles through follow-desktop and the four ZeroOS themes.
    pub fn cycle_theme(mut self: Pin<&mut Self>) {
        let next = match self.theme_choice().to_string().as_str() {
            "auto" => "carbon",
            "carbon" => "light",
            "light" => "nord",
            "nord" => "violet",
            _ => "auto",
        };
        self.as_mut().set_theme(QString::from(next));
    }

    /// Re-reads the desktop colour scheme when the theme follows the desktop.
    pub fn refresh_desktop_theme(mut self: Pin<&mut Self>) {
        if self.theme_choice().to_string() == "auto" {
            let palette = read_desktop_theme();
            if self.theme_id().to_string() != palette {
                self.as_mut().set_theme_id(QString::from(palette));
            }
        }
    }

    /// Sets the transcript density (`summary`, `normal`, `verbose`).
    pub fn select_transcript_density(mut self: Pin<&mut Self>, density: QString) {
        let raw = density.to_string().trim().to_ascii_lowercase();
        let norm = match raw.as_str() {
            "summary" | "normal" | "verbose" => raw.as_str(),
            _ => "normal",
        };
        self.as_mut().rust_mut().config.transcript_density = String::from(norm);
        self.as_mut().set_transcript_density(QString::from(norm));
        self.persist();
    }

    /// Sets the model routing policy (`auto`, `local`, `cloud_fallback`).
    pub fn select_routing_policy(mut self: Pin<&mut Self>, policy: QString) {
        let raw = policy.to_string().trim().to_ascii_lowercase();
        let norm = match raw.as_str() {
            "auto" | "local" | "cloud_fallback" => raw.as_str(),
            _ => "auto",
        };
        self.as_mut().rust_mut().config.routing_policy = String::from(norm);
        self.as_mut().set_routing_policy(QString::from(norm));
        self.persist();
    }

    /// Toggles the left sidebar open or collapsed.
    pub fn toggle_sidebar(mut self: Pin<&mut Self>) {
        let next = !*self.sidebar_open();
        self.as_mut().rust_mut().config.sidebar_open = next;
        self.as_mut().set_sidebar_open(next);
        self.persist();
    }

    /// Toggles the right Context Inspector open or collapsed.
    pub fn toggle_inspector(mut self: Pin<&mut Self>) {
        let next = !*self.inspector_open();
        self.as_mut().rust_mut().config.inspector_open = next;
        self.as_mut().set_inspector_open(next);
        self.persist();
    }

    /// Toggles the draggable chibi Mini-Body widget visibility.
    pub fn toggle_mini_visible(mut self: Pin<&mut Self>) {
        let next = !*self.mini_visible();
        self.as_mut().rust_mut().config.mini_visible = next;
        self.as_mut().set_mini_visible(next);
        self.persist();
    }

    /// Persists a normalized `(x, y)` Mini-Body position inside `0.0..=1.0`.
    pub fn set_mini_position(mut self: Pin<&mut Self>, x: f64, y: f64) {
        let cx = if x.is_finite() {
            x.clamp(0.0, 1.0)
        } else {
            0.99
        };
        let cy = if y.is_finite() {
            y.clamp(0.0, 1.0)
        } else {
            0.80
        };
        self.as_mut().rust_mut().config.mini_x = cx;
        self.as_mut().rust_mut().config.mini_y = cy;
        self.as_mut().set_mini_x(cx);
        self.as_mut().set_mini_y(cy);
        self.persist();
    }

    /// Resets the Mini-Body widget to its default bottom-right corner.
    pub fn reset_mini_position(self: Pin<&mut Self>) {
        self.set_mini_position(0.99, 0.80);
    }

    /// Adds a local file path reference for the next composer message (`AG-270`).
    pub fn add_attachment(mut self: Pin<&mut Self>, path: QString) {
        let raw = path.to_string();
        let trimmed = raw.trim().strip_prefix("file://").unwrap_or(raw.trim());
        if trimmed.is_empty() {
            return;
        }
        let existing = self.attached_paths().to_string();
        let mut list: Vec<String> = existing
            .lines()
            .map(str::trim)
            .filter(|s| !s.is_empty())
            .map(String::from)
            .collect();
        if !list.iter().any(|p| p == trimmed) && list.len() < 8 {
            list.push(String::from(trimmed));
        }
        self.as_mut()
            .set_attached_paths(QString::from(&list.join("\n")));
    }

    /// Removes one attached file path reference.
    pub fn remove_attachment(mut self: Pin<&mut Self>, path: QString) {
        let target = path.to_string();
        let existing = self.attached_paths().to_string();
        let list: Vec<&str> = existing
            .lines()
            .map(str::trim)
            .filter(|s| !s.is_empty() && *s != target.trim())
            .collect();
        self.as_mut()
            .set_attached_paths(QString::from(&list.join("\n")));
    }

    /// Clears all attached file path references.
    pub fn clear_attachments(mut self: Pin<&mut Self>) {
        self.as_mut().set_attached_paths(QString::from(""));
    }

    /// Updates the sidebar conversation search filter string.
    pub fn filter_conversations(mut self: Pin<&mut Self>, query: QString) {
        self.as_mut().set_conversation_filter(query);
    }

    /// Handles composer submission and slash commands in standalone mode without faking an AI reply.
    pub fn submit_composer(mut self: Pin<&mut Self>, text: QString, steer: bool) {
        let raw = text.to_string();
        let trimmed = raw.trim();
        if trimmed.is_empty() {
            return;
        }
        if let Some(cmd) = trimmed.strip_prefix('/') {
            let token = cmd
                .split_whitespace()
                .next()
                .unwrap_or("")
                .to_ascii_lowercase();
            match token.as_str() {
                "new" => {
                    self.start_new_chat(false);
                    return;
                }
                "incognito" => {
                    self.start_new_chat(true);
                    return;
                }
                "chat" | "code" | "studio" | "browser" | "talk" => {
                    self.set_mode(QString::from(token.as_str()));
                    return;
                }
                "projects" | "tools" | "memory" | "settings" => {
                    self.set_sidebar_view(QString::from(token.as_str()));
                    return;
                }
                "theme" => {
                    self.cycle_theme();
                    return;
                }
                "stop" => {
                    self.trigger_emergency_stop();
                    return;
                }
                "unlock" => {
                    self.request_unlock();
                    return;
                }
                "clear" => {
                    self.as_mut().clear_attachments();
                    self.as_mut().dismiss_notice();
                    return;
                }
                _ => {}
            }
        }

        let action = if steer { "steer" } else { "queue" };
        let attach_count = self
            .attached_paths()
            .to_string()
            .lines()
            .filter(|s| !s.trim().is_empty())
            .count();
        let attach_note = if attach_count > 0 {
            format!(" with {attach_count} path ref(s)")
        } else {
            String::new()
        };
        let _ = (action, attach_note);
        self.as_mut().set_composer_notice(QString::from(
            "Not sent: Zero's core is not running yet. Chat with Zero arrives in phase P2.",
        ));
    }

    /// Handles task lifecycle actions (`interrupt`, `resume`, `cancel`, `undo`).
    pub fn request_task_action(mut self: Pin<&mut Self>, action: QString) {
        let act = action.to_string().trim().to_ascii_lowercase();
        let msg = if act == "resume" && *self.emergency_stopped() {
            String::from(
                "Resuming after an Emergency Stop asks for your password, once Zero's core runs (phase P2).",
            )
        } else {
            format!(
                "Nothing to {act}: no task is running. Task controls work once Zero's core runs (phase P2)."
            )
        };
        self.as_mut().set_composer_notice(QString::from(&msg));
    }

    /// Triggers or displays Emergency Stop status (`SR-33`).
    pub fn trigger_emergency_stop(mut self: Pin<&mut Self>) {
        let next = !*self.emergency_stopped();
        self.as_mut().set_emergency_stopped(next);
        self.as_mut().set_task_state_text(QString::from(if next {
            "Emergency Stopped"
        } else {
            "Idle"
        }));
        let msg = if next {
            "Emergency Stop is on. Zero's core is not running, so nothing else needed stopping."
        } else {
            "Emergency Stop is off."
        };
        self.as_mut().set_composer_notice(QString::from(msg));
    }

    /// Displays the polkit history-unlock requirement (`AG-262`) with `request_id`.
    pub fn request_unlock(mut self: Pin<&mut Self>) {
        self.as_mut().set_composer_notice(QString::from(
            "Older conversations open with your password once Zero's core runs (phase P2).",
        ));
    }

    /// Returns to the empty Chat welcome state (`incognito` marks post-v1 private mode).
    pub fn start_new_chat(mut self: Pin<&mut Self>, incognito: bool) {
        self.as_mut().set_incognito_active(incognito);
        self.as_mut().set_mode(QString::from("chat"));
        if incognito {
            self.as_mut().set_composer_notice(QString::from(
                "Incognito chats come after version 1; this chat is a normal one.",
            ));
        } else {
            self.as_mut().set_composer_notice(QString::from(""));
        }
    }

    /// Re-reads `/run/zeroos/health.json`, workspace git HEAD, socket, and mini art.
    pub fn refresh_status(mut self: Pin<&mut Self>) {
        let snap = collect_snapshot(self.standalone);
        self.as_mut().set_core_connected(snap.core_connected);
        self.as_mut()
            .set_core_status_text(QString::from(&snap.core_status_text));
        self.as_mut()
            .set_gpu_status_text(QString::from(&snap.gpu_status_text));
        self.as_mut()
            .set_health_summary_text(QString::from(&snap.health_summary_text));
        self.as_mut()
            .set_workspace_name(QString::from(&snap.workspace_name));
        self.as_mut()
            .set_git_branch(QString::from(&snap.git_branch));
        self.as_mut()
            .set_persona_history_summary(QString::from(&snap.persona_history_summary));
        self.as_mut()
            .set_has_private_mini_art(snap.has_private_mini_art);
        self.as_mut()
            .set_mini_frame_path(QString::from(&snap.mini_frame_path));
    }

    /// Opens an allowlisted companion desktop application by key (see `COMPANION_APPS`).
    pub fn launch_external_app(mut self: Pin<&mut Self>, app_key: QString) {
        let key = app_key.to_string();
        let Some((_, program, label)) = COMPANION_APPS.iter().find(|(k, _, _)| *k == key) else {
            self.as_mut()
                .set_composer_notice(QString::from("Unknown application."));
            return;
        };
        if !is_on_path(program) {
            self.as_mut().set_composer_notice(QString::from(&format!(
                "{label} is not installed on this computer."
            )));
            return;
        }
        match Command::new(program)
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
        {
            Ok(_) => self.as_mut().set_composer_notice(QString::from("")),
            Err(err) => self
                .as_mut()
                .set_composer_notice(QString::from(&format!("Could not open {label}: {err}."))),
        }
    }

    /// Starts listening for second launches on the instance socket (see `crate::instance`).
    pub fn start_instance_listener(self: Pin<&mut Self>) {
        let qt_thread = self.qt_thread();
        let bound = crate::instance::listen(move |request| {
            let _ = qt_thread.queue(move |mut qobject| {
                let (mode, toggle) = match request {
                    Request::Toggle(mode) => (mode, true),
                    Request::Show(mode) => (Some(mode), false),
                    Request::Open(path) => {
                        qobject
                            .as_mut()
                            .set_pending_open(QString::from(&format!("file://{path}")));
                        qobject.as_mut().set_surface_shown(true);
                        return;
                    }
                };
                let shown = *qobject.surface_shown();
                if toggle && shown && mode.is_none() {
                    qobject.as_mut().set_surface_shown(false);
                    return;
                }
                if let Some(m) = mode {
                    qobject.as_mut().set_mode(QString::from(m.as_str()));
                }
                qobject.as_mut().set_surface_shown(true);
            });
        });
        if !bound {
            eprintln!(
                "zeroai-app: instance socket unavailable; a second launch opens a second app"
            );
        }
    }

    /// Hides the surface; the app keeps running and shows again on the next launch request.
    pub fn hide_surface(mut self: Pin<&mut Self>) {
        self.as_mut().set_surface_shown(false);
    }

    /// Reads a local text file for the artifact panel (at most 1 MiB, UTF-8 only).
    pub fn read_text_file(&self, url: QString) -> QString {
        const MAX: u64 = 1024 * 1024;
        let raw = url.to_string();
        let path = raw.strip_prefix("file://").unwrap_or(&raw);
        match std::fs::metadata(path) {
            Ok(meta) if meta.is_file() && meta.len() <= MAX => std::fs::read_to_string(path)
                .map_or_else(|_| QString::from(""), |t| QString::from(&t)),
            _ => QString::from(""),
        }
    }

    /// Clears the inline notice banner.
    pub fn dismiss_notice(mut self: Pin<&mut Self>) {
        self.as_mut().set_composer_notice(QString::from(""));
    }
}

//! Entry point for `zeroai-app`.

use cxx_qt_lib::{QGuiApplication, QQmlApplicationEngine, QUrl};
use std::process::ExitCode;
use zeroai_app::bridge::set_startup_options;
use zeroai_app::cli::{help_text, parse_args};

fn main() -> ExitCode {
    let opts = match parse_args(std::env::args().skip(1)) {
        Ok(opts) => opts,
        Err(err) => {
            eprintln!("error: {err}");
            return ExitCode::from(2);
        }
    };
    if opts.show_help {
        print!("{}", help_text());
        return ExitCode::SUCCESS;
    }

    // Version 2: one resident surface. A second launch asks the running one to toggle.
    if !opts.windowed {
        let line = opts.open.as_ref().map_or_else(
            || {
                opts.mode.map_or_else(
                    || String::from("toggle"),
                    |m| format!("toggle {}", m.as_str()),
                )
            },
            |path| format!("open {path}"),
        );
        if zeroai_app::instance::forward(&line) {
            return ExitCode::SUCCESS;
        }
        // On Wayland the window is a layer-shell surface under the status bar, not a window
        // with a title bar. It must be chosen before the Qt application exists.
        if std::env::var_os("WAYLAND_DISPLAY").is_some() {
            // SAFETY: no other thread exists yet, so nothing reads the environment concurrently.
            unsafe { std::env::set_var("QT_WAYLAND_SHELL_INTEGRATION", "layer-shell") };
        }
    }

    set_startup_options(opts);

    let mut app = QGuiApplication::new();
    let mut engine = QQmlApplicationEngine::new();
    let url = QUrl::from("qrc:/qt/qml/org/zeroos/zeroai/app/qml/Main.qml");
    if let Some(mut engine_mut) = engine.as_mut() {
        engine_mut
            .as_mut()
            .on_object_creation_failed(|_, failed_url| {
                eprintln!("zeroai-app: failed to load {failed_url}");
                std::process::exit(1);
            })
            .release();
        engine_mut.load(&url);
    } else {
        eprintln!("zeroai-app: failed to initialize QQmlApplicationEngine");
        return ExitCode::from(1);
    }

    if let Some(app_mut) = app.as_mut() {
        let code = app_mut.exec();
        if code != 0 {
            return ExitCode::from(1);
        }
    }
    ExitCode::SUCCESS
}

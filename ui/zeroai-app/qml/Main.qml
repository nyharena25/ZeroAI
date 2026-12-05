import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.layershell as LayerShell
import org.kde.taskmanager as TaskManager
import org.zeroos.zeroai.app

/**
 * Root surface of zeroai-app (AG-291; version 2). Not a window: on Wayland it is a layer-shell
 * surface anchored to every edge that keeps the status bar's reserved strip, so the bar stays
 * visible above it and there is no title bar or close button. It stays resident; the status
 * bar pill, Meta+6 or a second launch shows or hides it (see src/instance.rs), and switching
 * Space hides it. --windowed opens a normal window for development.
 * Layout (after the owner's mock and Google AI Studio): sidebar | mode tabs over the view |
 * Run settings, which becomes the artifact panel while an artifact is open (as in Claude).
 */
ApplicationWindow {
    id: win

    visible: controller.windowed_mode || controller.surface_shown
    width: 1440
    height: 860
    minimumWidth: 980
    minimumHeight: 620
    title: "ZeroAI"
    color: theme.bgVoid

    /** Height of the ZeroOS status bar kept visible above the surface (zeroos-status-bar). */
    readonly property int statusBarHeight: 44
    /** The Space shown when the surface was last placed; a different one hides it. */
    property string shownOnDesktop: ""
    flags: controller.windowed_mode ? Qt.Window : Qt.FramelessWindowHint

    LayerShell.Window.scope: "zeroai-app"
    LayerShell.Window.layer: LayerShell.Window.LayerTop
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
                               | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    /* Cover the spine and the dock as the owner's mock does, but keep the status bar's strip:
       ignore other reserved strips (-1) and leave the bar's height at the top. */
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.margins.top: win.statusBarHeight
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityOnDemand

    /** Rust cxx-qt controller binding CLI, app-ui.toml, and passive status. */
    ZeroAiAppController {
        id: controller
        Component.onCompleted: if (!windowed_mode) start_instance_listener()
    }

    /** Shared theme palette, following the desktop unless chosen in Settings. */
    Theme {
        id: theme
        themeId: controller.theme_id
    }

    /** The session's artifacts. */
    ArtifactStore {
        id: artifacts
        controller: controller
    }

    /* A file asked for with --open (at start or from a second launch) opens as an artifact. */
    Connections {
        target: controller
        function onPending_openChanged() { win.openPending(); }
    }
    Component.onCompleted: openPending()

    /** Opens the pending --open file, if any, as an artifact. */
    function openPending() {
        const url = String(controller.pending_open);
        if (url.length === 0) return;
        controller.pending_open = "";
        if (!artifacts.addFile(url)) controller.composer_notice = "This file can't be shown (text over 1 MiB or not UTF-8).";
    }

    /* Switching Space hides the surface; the pill or Meta+6 brings it back. */
    TaskManager.VirtualDesktopInfo {
        id: desktops
        onCurrentDesktopChanged: {
            const now = String(currentDesktop);
            // The first value arrives at start-up: remember it, hide only on a real switch.
            if (win.shownOnDesktop !== "" && now !== win.shownOnDesktop && !controller.windowed_mode)
                controller.hide_surface();
            win.shownOnDesktop = now;
        }
    }

    /* Follow the desktop's theme and refresh the status every 10 s while shown. */
    Timer {
        interval: 10000
        running: win.visible
        repeat: true
        onTriggered: {
            controller.refresh_desktop_theme();
            controller.refresh_status();
        }
    }

    Shortcut { sequence: "Ctrl+1"; onActivated: controller.set_mode("chat") }
    Shortcut { sequence: "Ctrl+2"; onActivated: controller.set_mode("code") }
    Shortcut { sequence: "Ctrl+3"; onActivated: controller.set_mode("studio") }
    Shortcut { sequence: "Ctrl+4"; onActivated: controller.set_mode("browser") }
    Shortcut { sequence: "Ctrl+5"; onActivated: controller.set_mode("talk") }
    Shortcut { sequence: "Ctrl+N"; onActivated: controller.start_new_chat(false) }
    Shortcut { sequence: "Ctrl+Shift+M"; onActivated: controller.set_sidebar_view("memory") }
    Shortcut { sequence: "Ctrl+,"; onActivated: controller.set_sidebar_view("settings") }
    Shortcut { sequence: "Ctrl+B"; onActivated: controller.toggle_sidebar() }
    Shortcut { sequence: "Ctrl+I"; onActivated: controller.toggle_inspector() }
    Shortcut { sequence: "Escape"; onActivated: { if (artifacts.current >= 0) artifacts.current = -1; else controller.dismiss_notice(); } }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Sidebar {
            visible: controller.sidebar_open
            Layout.preferredWidth: 264
            Layout.fillHeight: true
            controller: controller
            theme: theme
            artifacts: artifacts
        }
        Rectangle { visible: controller.sidebar_open; Layout.preferredWidth: 1; Layout.fillHeight: true; color: theme.borderSubtle }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            TopBar {
                Layout.fillWidth: true
                controller: controller
                theme: theme
            }

            /* One-line notice: what just happened, in plain words. */
            Rectangle {
                visible: controller.composer_notice !== ""
                Layout.fillWidth: true
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                Layout.preferredHeight: 36
                radius: theme.radiusSmall
                color: controller.emergency_stopped ? theme.roseSoft : theme.amberSoft
                border.width: 1
                border.color: Qt.alpha(controller.emergency_stopped ? theme.rose : theme.amber, 0.35)
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: theme.pad
                    anchors.rightMargin: 4
                    spacing: 8
                    Icon { name: controller.emergency_stopped ? "shield-alert" : "alert-triangle"; size: 14; color: controller.emergency_stopped ? theme.rose : theme.amber }
                    Text { text: controller.composer_notice; color: theme.inkPrimary; font.pixelSize: theme.fontBody; elide: Text.ElideRight; Layout.fillWidth: true }
                    ActionButton { theme: theme; kind: "quiet"; iconName: "x"; tip: "Dismiss (Esc)"; onClicked: controller.dismiss_notice() }
                }
            }

            /* The current view; a sidebar page replaces the mode views while it is open. */
            Item {
                id: stage
                Layout.fillWidth: true
                Layout.fillHeight: true

                ChatView {
                    anchors.fill: parent
                    visible: controller.active_sidebar_view === "" && controller.active_mode === "chat"
                    controller: controller
                    theme: theme
                    artifacts: artifacts
                }
                CodeView {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 4
                    visible: controller.active_sidebar_view === "" && controller.active_mode === "code"
                    controller: controller
                    theme: theme
                }
                StudioView {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 4
                    visible: controller.active_sidebar_view === "" && controller.active_mode === "studio"
                    controller: controller
                    theme: theme
                }
                BrowserView {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 4
                    visible: controller.active_sidebar_view === "" && controller.active_mode === "browser"
                    controller: controller
                    theme: theme
                }
                TalkView {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 4
                    visible: controller.active_sidebar_view === "" && controller.active_mode === "talk"
                    controller: controller
                    theme: theme
                }
                SidebarViews {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 4
                    visible: controller.active_sidebar_view !== ""
                    controller: controller
                    theme: theme
                    artifacts: artifacts
                }

                MiniBody {
                    controller: controller
                    theme: theme
                }
            }
        }

        /* Right panel: the open artifact (wide, as in Claude) or Run settings. */
        Rectangle { visible: artifacts.current >= 0 || controller.inspector_open; Layout.preferredWidth: 1; Layout.fillHeight: true; color: theme.borderSubtle }
        ArtifactPanel {
            visible: artifacts.current >= 0
            Layout.preferredWidth: Math.round(win.width * 0.42)
            Layout.fillHeight: true
            controller: controller
            theme: theme
            artifacts: artifacts
        }
        Inspector {
            visible: artifacts.current < 0 && controller.inspector_open
            Layout.preferredWidth: 340
            Layout.fillHeight: true
            controller: controller
            theme: theme
        }
    }
}

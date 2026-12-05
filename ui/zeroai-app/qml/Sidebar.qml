import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Left sidebar (version 2; after Google AI Studio): flat sections. Chat (New chat, Chat),
 * Create (Artifacts, Studio), Manage (Projects, Tools and skills, Memory and audit), the
 * conversations, and the owner with Settings and Emergency Stop. Every row opens its page.
 */
Rectangle {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Shared Theme palette object. */
    required property var theme
    /** The session's artifacts (for the count). */
    required property var artifacts

    color: theme.bgTree

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        anchors.topMargin: 14
        spacing: 2

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.bottomMargin: 12
            spacing: 8
            Text { text: "ZeroAI"; color: theme.inkPrimary; font.pixelSize: 20; font.weight: Font.DemiBold; Layout.fillWidth: true }
            ActionButton { theme: root.theme; kind: "quiet"; iconName: "panel-left"; tip: "Hide sidebar (Ctrl+B)"; onClicked: controller.toggle_sidebar() }
        }

        SectionLabel { theme: root.theme; text: "Chat"; Layout.leftMargin: 10; Layout.bottomMargin: 2 }
        NavItem { theme: root.theme; text: "New chat"; iconName: "plus"; trailing: "Ctrl+N"; onClicked: controller.start_new_chat(false) }
        NavItem {
            theme: root.theme
            text: "Chat"
            iconName: "chat"
            selected: controller.active_sidebar_view === "" && controller.active_mode === "chat"
            onClicked: controller.set_mode("chat")
        }

        SectionLabel { theme: root.theme; text: "Create"; Layout.leftMargin: 10; Layout.topMargin: 14; Layout.bottomMargin: 2 }
        NavItem {
            theme: root.theme
            text: "Artifacts"
            iconName: "file"
            trailing: root.artifacts.items.length > 0 ? String(root.artifacts.items.length) : ""
            selected: controller.active_sidebar_view === "artifacts"
            onClicked: controller.set_sidebar_view("artifacts")
        }
        NavItem {
            theme: root.theme
            text: "Studio"
            iconName: "layers"
            selected: controller.active_sidebar_view === "" && controller.active_mode === "studio"
            onClicked: controller.set_mode("studio")
        }

        SectionLabel { theme: root.theme; text: "Manage"; Layout.leftMargin: 10; Layout.topMargin: 14; Layout.bottomMargin: 2 }
        NavItem { theme: root.theme; text: "Projects"; iconName: "folder"; selected: controller.active_sidebar_view === "projects"; onClicked: controller.set_sidebar_view("projects") }
        NavItem { theme: root.theme; text: "Tools & skills"; iconName: "wrench"; selected: controller.active_sidebar_view === "tools"; onClicked: controller.set_sidebar_view("tools") }
        NavItem { theme: root.theme; text: "Memory & audit"; iconName: "database"; selected: controller.active_sidebar_view === "memory"; onClicked: controller.set_sidebar_view("memory") }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 10
            Layout.topMargin: 14
            SectionLabel { theme: root.theme; text: "Conversations" }
            ActionButton { theme: root.theme; kind: "quiet"; text: "Unlock"; implicitHeight: 22; tip: "Older conversations open with your password"; onClicked: controller.request_unlock() }
        }
        Text {
            Layout.fillWidth: true
            Layout.leftMargin: 10
            Layout.rightMargin: 8
            Layout.topMargin: 4
            text: "No conversations yet. Zero keeps them once its core runs."
            color: theme.inkMuted
            font.pixelSize: theme.fontSmall
            wrapMode: Text.WordWrap
        }
        StageBadge { theme: root.theme; stage: "P2"; Layout.leftMargin: 10; Layout.topMargin: 4 }

        Item { Layout.fillHeight: true }

        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: theme.borderSubtle; Layout.bottomMargin: 6 }
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 6
            spacing: 8
            Rectangle {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                radius: 14
                color: theme.accentSoft
                Text { anchors.centerIn: parent; text: controller.display_name.charAt(0).toUpperCase(); color: theme.accentInk; font.pixelSize: theme.fontBody; font.weight: Font.Bold }
            }
            Text { text: controller.display_name; color: theme.inkPrimary; font.pixelSize: theme.fontBody; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
            ActionButton { theme: root.theme; kind: "quiet"; iconName: "settings"; selected: controller.active_sidebar_view === "settings"; tip: "Settings (Ctrl+,)"; onClicked: controller.set_sidebar_view("settings") }
            ActionButton {
                theme: root.theme
                kind: controller.emergency_stopped ? "danger" : "quiet"
                iconName: "stop"
                tip: controller.emergency_stopped ? "Emergency Stop is on: release" : "Emergency Stop"
                selected: controller.emergency_stopped
                onClicked: controller.trigger_emergency_stop()
            }
        }
    }
}

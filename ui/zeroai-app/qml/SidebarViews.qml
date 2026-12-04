import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

/**
 * The sidebar's pages (version 2): Artifacts, Projects, Tools and skills, Memory and audit, Settings.
 * Each is a Page; Settings holds the real preferences (theme, Zero's mini body, run
 * preferences) and the safety features with the phase they arrive in.
 */
Item {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Shared Theme palette object. */
    required property var theme
    /** The session's artifacts. */
    required property var artifacts

    /** A segmented choice: options [{key, label}], current key, and what to call on a pick. */
    component Choice: Rectangle {
        id: choice
        /** Options: [{ key, label }]. */
        property var options: []
        /** Key of the current option. */
        property string current: ""
        /** Emitted with the picked key. */
        signal picked(string key)
        implicitHeight: 34
        implicitWidth: choiceRow.implicitWidth + 6
        radius: root.theme.radiusSmall + 2
        color: root.theme.bgSubcard
        Row {
            id: choiceRow
            anchors.centerIn: parent
            spacing: 2
            Repeater {
                model: choice.options
                delegate: ActionButton {
                    required property var modelData
                    theme: root.theme
                    kind: "quiet"
                    implicitHeight: 28
                    text: modelData.label
                    selected: choice.current === modelData.key
                    onClicked: choice.picked(modelData.key)
                }
            }
        }
    }

    /** A settings row: label, explanation, and a control at the right. */
    component SettingRow: RowLayout {
        id: srow
        /** Name of the setting. */
        property string label
        /** One line on what it does. */
        property string help: ""
        /** The control. */
        default property alias control: holder.data
        Layout.fillWidth: true
        spacing: 12
        ColumnLayout {
            spacing: 1
            Layout.fillWidth: true
            Text { text: srow.label; color: root.theme.inkPrimary; font.pixelSize: root.theme.fontBody }
            Text { visible: text !== ""; text: srow.help; color: root.theme.inkMuted; font.pixelSize: root.theme.fontSmall; wrapMode: Text.WordWrap; Layout.fillWidth: true }
        }
        Item { id: holder; implicitWidth: childrenRect.width; implicitHeight: childrenRect.height }
    }

    /** "Back to chat" action of every page. */
    component BackButton: ActionButton {
        theme: root.theme
        iconName: "arrow-left"
        text: "Back"
        tip: "Return to the current mode"
        onClicked: root.controller.set_sidebar_view("")
    }

    FileDialog {
        id: openDialog
        title: "Open a file as an artifact"
        fileMode: FileDialog.OpenFiles
        nameFilters: ["Documents, code and images (*.md *.txt *.rs *.qml *.js *.ts *.py *.c *.h *.cpp *.go *.sh *.json *.toml *.yaml *.yml *.html *.css *.xml *.png *.jpg *.jpeg *.webp *.svg)", "All files (*)"]
        onAccepted: {
            for (const f of selectedFiles) {
                if (!root.artifacts.addFile(String(f)))
                    root.controller.composer_notice = "This file can't be shown (text over 1 MiB or not UTF-8).";
            }
        }
    }

    PageFrame {
        anchors.fill: parent
        visible: controller.active_sidebar_view === "artifacts"
        theme: root.theme
        title: "Artifacts"
        summary: "Documents, code and images of this session, opened beside the chat."
        icon: "file"
        actions: [ ActionButton { theme: root.theme; kind: "primary"; iconName: "plus"; text: "Open a file"; onClicked: openDialog.open() }, BackButton {} ]

        Card {
            theme: root.theme
            Layout.fillWidth: true
            Layout.fillHeight: true
            icon: "layers"
            title: "This session"
            subtitle: root.artifacts.items.length === 0 ? "" : root.artifacts.items.length + (root.artifacts.items.length === 1 ? " artifact" : " artifacts")
            spacing: 2
            Text {
                visible: root.artifacts.items.length === 0
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: theme.inkMuted
                font.pixelSize: theme.fontBody
                text: "Nothing open yet. Open a file, or click an attached file in the chat, to view it beside the conversation."
            }
            Repeater {
                model: root.artifacts.items
                delegate: ItemDelegate {
                    id: artRow
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    implicitHeight: 44
                    hoverEnabled: true
                    onClicked: root.artifacts.current = artRow.index
                    background: Rectangle { radius: theme.radiusSmall; color: root.artifacts.current === artRow.index ? theme.accentSoft : artRow.hovered ? theme.bgGhost : "transparent" }
                    contentItem: RowLayout {
                        spacing: 10
                        Icon { name: artRow.modelData.kind === "image" ? "image" : artRow.modelData.kind === "code" ? "code" : "file"; size: 16; color: theme.accentInk }
                        ColumnLayout {
                            spacing: 0
                            Layout.fillWidth: true
                            Text { text: artRow.modelData.name; color: theme.inkPrimary; font.pixelSize: theme.fontBody; elide: Text.ElideMiddle; Layout.fillWidth: true }
                            Text { text: decodeURIComponent(artRow.modelData.url.replace("file://", "")); color: theme.inkDim; font.pixelSize: theme.fontSmall; elide: Text.ElideMiddle; Layout.fillWidth: true }
                        }
                        ActionButton { theme: root.theme; kind: "quiet"; iconName: "external-link"; tip: "Open in its application"; onClicked: Qt.openUrlExternally(artRow.modelData.url) }
                        ActionButton { theme: root.theme; kind: "quiet"; iconName: "x"; tip: "Remove from this session (the file stays)"; onClicked: root.artifacts.remove(artRow.index) }
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }

        Card {
            theme: root.theme
            Layout.fillWidth: true
            icon: "spark"
            title: "Made by Zero"
            stage: "P2"
            Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                   text: "Documents, code and diagrams Zero writes appear here with every version, so you can compare, restore, copy or export them." }
        }
    }

    PageFrame {
        anchors.fill: parent
        visible: controller.active_sidebar_view === "projects"
        theme: root.theme
        title: "Projects"
        summary: "A project gives Zero its own instructions, folders and memory."
        icon: "folder"
        actions: [ ActionButton { theme: root.theme; kind: "primary"; iconName: "plus"; text: "New project"; stage: "after v1" }, BackButton {} ]
        Card {
            theme: root.theme
            Layout.fillWidth: true
            icon: "folder"
            title: "No projects yet"
            stage: "after v1"
            Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                   text: "Each project will name the folders Zero may read and keep its own conversations and memory." }
        }
    }

    PageFrame {
        anchors.fill: parent
        visible: controller.active_sidebar_view === "tools"
        theme: root.theme
        title: "Tools & skills"
        summary: "What Zero can use, and the skills it activates for a task (up to three)."
        icon: "wrench"
        actions: BackButton {}
        GridLayout {
            Layout.fillWidth: true
            columns: width > 800 ? 2 : 1
            columnSpacing: theme.gap
            rowSpacing: theme.gap
            Card {
                theme: root.theme
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon: "wrench"
                title: "Tools"
                stage: "P2"
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                       text: "Each tool shows its risk level and whether it needs your approval or your password." }
            }
            Card {
                theme: root.theme
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon: "spark"
                title: "Skills"
                stage: "P2"
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                       text: "Skills are sorted by topic; Zero turns on at most three per task." }
            }
        }
    }

    PageFrame {
        anchors.fill: parent
        visible: controller.active_sidebar_view === "memory"
        theme: root.theme
        title: "Memory & audit"
        summary: "What Zero remembers, every action it took, and undo."
        icon: "database"
        actions: BackButton {}
        GridLayout {
            Layout.fillWidth: true
            columns: width > 800 ? 3 : 1
            columnSpacing: theme.gap
            rowSpacing: theme.gap
            Card {
                theme: root.theme
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon: "database"
                title: "Memory"
                stage: "P2"
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                       text: "Review and forget what Zero remembers. Older items open with your password." }
                ActionButton { theme: root.theme; iconName: "unlock"; text: "Unlock older items"; onClicked: controller.request_unlock() }
            }
            Card {
                theme: root.theme
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon: "shield"
                title: "Audit log"
                stage: "P2"
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                       text: "Every action Zero takes, in a log that cannot be changed without it showing." }
            }
            Card {
                theme: root.theme
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon: "undo"
                title: "Undo"
                stage: "P2"
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                       text: "Undo the last task Zero ran, step by step in reverse." }
                ActionButton { theme: root.theme; iconName: "undo"; text: "Undo last task"; onClicked: controller.request_task_action("undo") }
            }
        }
    }

    PageFrame {
        anchors.fill: parent
        visible: controller.active_sidebar_view === "settings"
        theme: root.theme
        title: "Settings"
        summary: "Saved on this computer and applied at once."
        icon: "settings"
        actions: BackButton {}

        Card {
            theme: root.theme
            Layout.fillWidth: true
            icon: "palette"
            title: "Appearance"
            SettingRow {
                label: "Theme"
                help: "Follow ZeroOS uses the desktop's theme and changes with it."
                Choice {
                    options: [{ key: "auto", label: "Follow ZeroOS" }, { key: "carbon", label: "Carbon" }, { key: "light", label: "Light" },
                              { key: "nord", label: "Nord" }, { key: "violet", label: "Violet" }]
                    current: controller.theme_choice
                    onPicked: key => controller.set_theme(key)
                }
            }
            SettingRow {
                label: "Zero's mini body"
                help: "Zero standing over the view, bottom right."
                RowLayout {
                    spacing: theme.gap
                    ActionButton { theme: root.theme; text: "Back to corner"; enabled: controller.mini_visible; onClicked: controller.reset_mini_position() }
                    Switch { checked: controller.mini_visible; onToggled: controller.toggle_mini_visible() }
                }
            }
        }

        Card {
            theme: root.theme
            Layout.fillWidth: true
            icon: "sliders"
            title: "How Zero answers"
            subtitle: "saved now, used once Zero's core runs (P2)"
            SettingRow {
                label: "Model"
                help: "Local keeps every request on this computer; Cloud fallback may use cloud AI for cloud-allowed data only."
                Choice {
                    options: [{ key: "auto", label: "Auto" }, { key: "local", label: "Local only" }, { key: "cloud_fallback", label: "Cloud fallback" }]
                    current: controller.routing_policy
                    onPicked: key => controller.select_routing_policy(key)
                }
            }
            SettingRow {
                label: "Detail in replies"
                help: "How much of Zero's steps the chat shows."
                Choice {
                    options: [{ key: "summary", label: "Summary" }, { key: "normal", label: "Normal" }, { key: "verbose", label: "Verbose" }]
                    current: controller.transcript_density
                    onPicked: key => controller.select_transcript_density(key)
                }
            }
        }

        Card {
            theme: root.theme
            Layout.fillWidth: true
            icon: "shield"
            accent: theme.emerald
            title: "Privacy & safety"
            InfoRow { theme: root.theme; label: "Older conversations need your password"; stage: "P2" }
            InfoRow { theme: root.theme; label: "Private data never sent to cloud AI"; stage: "P2" }
            InfoRow { theme: root.theme; label: "Face Guard: locks when someone else is at the screen"; stage: "P3" }
            InfoRow { theme: root.theme; label: "Emergency Stop"; value: controller.emergency_stopped ? "On" : "Off"; tone: controller.emergency_stopped ? "bad" : "muted" }
        }

        Card {
            theme: root.theme
            Layout.fillWidth: true
            icon: "mic"
            title: "Voice"
            InfoRow { theme: root.theme; label: "Languages"; value: "French and English"; tone: "muted" }
            InfoRow { theme: root.theme; label: "Zero's voice"; stage: "P3" }
            InfoRow { theme: root.theme; label: "Persona versions"; value: controller.persona_history_summary === "Not connected yet" ? "None saved" : controller.persona_history_summary; tone: "muted" }
        }
    }
}

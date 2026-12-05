import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Run settings (version 2; after Google AI Studio's panel): every parameter of Zero in one flat
 * column. Zero's state first, then its model and routing, approvals, reply detail, tools,
 * context, privacy and budget, and an advanced part (this computer, apps, appearance).
 * Real preferences are saved at once; a part not built yet carries its phase.
 */
Rectangle {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Shared Theme palette object. */
    required property var theme

    /** Companion applications: key, label, icon. */
    readonly property var apps: [
        { key: "code", label: "VS Code", icon: "code" },
        { key: "konsole", label: "Konsole", icon: "terminal" },
        { key: "dolphin", label: "Dolphin", icon: "folder" },
        { key: "firefox", label: "Firefox", icon: "globe" },
        { key: "onlyoffice", label: "ONLYOFFICE", icon: "file" },
        { key: "artcraft", label: "Artcraft", icon: "image" }
    ]
    /** Keys of the installed companion applications. */
    readonly property var installed: controller.installed_apps.split(",").filter(k => k.length > 0)
    /** Colour of Zero's state. */
    readonly property color tone: controller.emergency_stopped ? theme.rose : controller.core_connected ? theme.emerald : theme.amber

    /** A segmented choice. */
    component Choice: Rectangle {
        id: choice
        /** Options: [{ key, label }]. */
        property var options: []
        /** Key of the current option. */
        property string current: ""
        /** Emitted with the picked key. */
        signal picked(string key)
        Layout.fillWidth: true
        implicitHeight: 34
        radius: root.theme.radiusSmall
        color: "transparent"
        border.width: 1
        border.color: root.theme.borderMedium
        RowLayout {
            anchors.fill: parent
            anchors.margins: 2
            spacing: 2
            Repeater {
                model: choice.options
                delegate: ActionButton {
                    required property var modelData
                    Layout.fillWidth: true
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

    color: theme.bgTree

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            Layout.leftMargin: 16
            Layout.rightMargin: 8
            Text { text: "Run settings"; color: theme.inkPrimary; font.pixelSize: theme.fontTitle + 1; font.weight: Font.DemiBold; Layout.fillWidth: true }
            ActionButton { theme: root.theme; kind: "quiet"; iconName: "refresh"; tip: "Check Zero's state again"; onClicked: controller.refresh_status() }
            ActionButton { theme: root.theme; kind: "quiet"; iconName: "x"; tip: "Close (Ctrl+I)"; onClicked: controller.toggle_inspector() }
        }

        Flickable {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: col.implicitHeight + 24
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}

            ColumnLayout {
                id: col
                x: 16
                width: scroll.width - 32
                spacing: 16

                /* Zero and its model: the important part, framed. */
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: modelCol.implicitHeight + 24
                    radius: theme.radius
                    color: Qt.alpha(root.tone, 0.06)
                    border.width: 1
                    border.color: Qt.alpha(root.tone, 0.4)
                    ColumnLayout {
                        id: modelCol
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                        spacing: 6
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Rectangle { Layout.preferredWidth: 9; Layout.preferredHeight: 9; radius: 4.5; color: root.tone }
                            Text {
                                text: controller.emergency_stopped ? "Emergency Stop on" : controller.core_connected ? "Zero is ready" : "Core not running"
                                color: theme.inkPrimary
                                font.pixelSize: theme.fontTitle + 1
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            StageBadge { theme: root.theme; stage: "P2"; visible: !controller.core_connected }
                        }
                        Text { text: "Qwen3.5-9B · local brain"; color: theme.inkSecondary; font.pixelSize: theme.fontBody; font.family: theme.fontMono }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            color: theme.inkMuted
                            font.pixelSize: theme.fontSmall
                            text: "Runs on this laptop through llama-server, loaded when Zero's core starts. Cloud models are used only for cloud-allowed data."
                        }
                    }
                }

                PanelSection {
                    theme: root.theme
                    title: "Model routing"
                    Choice {
                        options: [{ key: "auto", label: "Auto" }, { key: "local", label: "Local only" }, { key: "cloud_fallback", label: "Cloud fallback" }]
                        current: controller.routing_policy
                        onPicked: key => controller.select_routing_policy(key)
                    }
                    Text {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: theme.inkMuted
                        font.pixelSize: theme.fontSmall
                        text: controller.routing_policy === "local" ? "Every request stays on this computer."
                            : controller.routing_policy === "cloud_fallback" ? "Cloud AI only when the local model is not enough, for cloud-allowed data."
                            : "Zero picks local first and asks before using the cloud."
                    }
                }

                PanelSection {
                    theme: root.theme
                    title: "Approvals"
                    InfoRow { theme: root.theme; label: "Small actions"; value: "Run, logged"; tone: "muted" }
                    InfoRow { theme: root.theme; label: "Changes"; value: "Ask with a card"; tone: "muted" }
                    InfoRow { theme: root.theme; label: "System changes"; value: "Ask your password"; tone: "muted" }
                }

                PanelSection {
                    theme: root.theme
                    title: "Reply detail"
                    Choice {
                        options: [{ key: "summary", label: "Summary" }, { key: "normal", label: "Normal" }, { key: "verbose", label: "Verbose" }]
                        current: controller.transcript_density
                        onPicked: key => controller.select_transcript_density(key)
                    }
                }

                PanelSection {
                    theme: root.theme
                    title: "Tools"
                    actions: ActionButton { theme: root.theme; kind: "quiet"; text: "Manage"; implicitHeight: 26; onClicked: controller.set_sidebar_view("tools") }
                    SwitchRow { theme: root.theme; label: "Files & system"; stage: "P2" }
                    SwitchRow { theme: root.theme; label: "Web search (isolated browser)"; stage: "P5" }
                    SwitchRow { theme: root.theme; label: "Documents (ONLYOFFICE)"; stage: "P5" }
                    SwitchRow { theme: root.theme; label: "Code (VS Code, worktrees)"; stage: "P5" }
                    SwitchRow { theme: root.theme; label: "Images and video"; stage: "P5" }
                    SwitchRow { theme: root.theme; label: "Voice"; stage: "P3" }
                }

                PanelSection {
                    theme: root.theme
                    title: "Context"
                    stage: "P2"
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 6
                        radius: 3
                        color: theme.bgGhost
                    }
                    Text { text: "Used tokens show here during a conversation."; color: theme.inkMuted; font.pixelSize: theme.fontSmall }
                }

                PanelSection {
                    theme: root.theme
                    title: "Privacy & budget"
                    InfoRow { theme: root.theme; label: "Data stays on"; value: "This computer"; tone: "good" }
                    InfoRow { theme: root.theme; label: "Sent to cloud AI"; value: "Nothing"; tone: "good" }
                    InfoRow { theme: root.theme; label: "Monthly cloud limit"; value: "$25"; tone: "muted" }
                    InfoRow { theme: root.theme; label: "Spent this month"; stage: "P5" }
                    InfoRow { theme: root.theme; label: "Oracle Twin sync"; stage: "P6" }
                }

                PanelSection {
                    theme: root.theme
                    title: "Advanced settings"
                    collapsible: true
                    expanded: false
                    InfoRow {
                        theme: root.theme
                        label: "System health"
                        value: controller.health_summary_text
                        tone: /^(ok|OK)$/.test(controller.health_summary_text) ? "good" : controller.health_summary_text === "Attention" ? "warn" : "muted"
                    }
                    Repeater {
                        model: root.apps
                        delegate: RowLayout {
                            id: appRow
                            required property var modelData
                            /** True when the application is installed. */
                            readonly property bool present: root.installed.indexOf(modelData.key) >= 0
                            Layout.fillWidth: true
                            spacing: 8
                            Icon { name: appRow.modelData.icon; size: 15; color: appRow.present ? theme.inkSecondary : theme.inkDim }
                            Text { text: appRow.modelData.label; color: appRow.present ? theme.inkPrimary : theme.inkMuted; font.pixelSize: theme.fontBody; Layout.fillWidth: true }
                            Text { visible: !appRow.present; text: "Not installed"; color: theme.inkDim; font.pixelSize: theme.fontSmall }
                            ActionButton { visible: appRow.present; theme: root.theme; kind: "quiet"; implicitHeight: 26; text: "Open"; onClicked: controller.launch_external_app(appRow.modelData.key) }
                        }
                    }
                    SwitchRow { theme: root.theme; label: "Zero's mini body"; checked: controller.mini_visible; onToggled: controller.toggle_mini_visible() }
                    ActionButton { theme: root.theme; text: "All settings"; iconName: "settings"; onClicked: controller.set_sidebar_view("settings") }
                }
            }
        }
    }
}

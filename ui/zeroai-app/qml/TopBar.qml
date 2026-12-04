import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Top bar (version 2; after the owner's mock): the five modes as tabs, Zero's state in one
 * small pill, and four tools that each open exactly one thing: older history (password),
 * Zero's mini body, Settings, and the Run settings panel.
 */
Rectangle {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Shared Theme palette object. */
    required property var theme

    /** The five modes: key, label, icon and shortcut. */
    readonly property var modes: [
        { key: "chat", label: "Chat", icon: "chat", keys: "Ctrl+1" },
        { key: "code", label: "Code", icon: "code", keys: "Ctrl+2" },
        { key: "studio", label: "Studio", icon: "layers", keys: "Ctrl+3" },
        { key: "browser", label: "Browser", icon: "globe", keys: "Ctrl+4" },
        { key: "talk", label: "Talk", icon: "mic", keys: "Ctrl+5" }
    ]
    /** True when the bar is narrow (an artifact is open): tabs show icons only. */
    readonly property bool compact: width < 900
    /** Colour of Zero's state. */
    readonly property color tone: controller.emergency_stopped ? theme.rose : controller.core_connected ? theme.emerald : theme.amber

    implicitHeight: 52
    color: "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 6

        ActionButton { theme: root.theme; visible: !controller.sidebar_open; kind: "quiet"; iconName: "panel-left"; tip: "Show sidebar (Ctrl+B)"; onClicked: controller.toggle_sidebar() }

        Rectangle {
            Layout.preferredHeight: 38
            Layout.preferredWidth: tabs.implicitWidth + 8
            radius: theme.radiusSmall + 2
            color: "transparent"
            border.width: 1
            border.color: theme.borderSubtle
            Row {
                id: tabs
                anchors.centerIn: parent
                spacing: 2
                Repeater {
                    model: root.modes
                    delegate: ActionButton {
                        required property var modelData
                        theme: root.theme
                        kind: "quiet"
                        implicitHeight: 30
                        iconName: modelData.icon
                        text: root.compact ? "" : modelData.label
                        tip: modelData.label + " (" + modelData.keys + ")"
                        selected: controller.active_sidebar_view === "" && controller.active_mode === modelData.key
                        onClicked: controller.set_mode(modelData.key)
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        /* Zero's state. */
        Rectangle {
            Layout.preferredHeight: 28
            Layout.preferredWidth: stateRow.implicitWidth + 20
            radius: 14
            color: Qt.alpha(root.tone, 0.12)
            border.width: 1
            border.color: Qt.alpha(root.tone, 0.4)
            Row {
                id: stateRow
                anchors.centerIn: parent
                spacing: 6
                Rectangle { width: 7; height: 7; radius: 3.5; color: root.tone; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    text: controller.emergency_stopped ? "Stopped" : controller.core_connected ? "Zero ready" : root.compact ? "P2" : "Core not running · P2"
                    color: root.tone
                    font.pixelSize: theme.fontSmall + 1
                    font.weight: Font.DemiBold
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        ActionButton { theme: root.theme; kind: "quiet"; iconName: "lock"; tip: "Unlock older conversations (password)"; onClicked: controller.request_unlock() }
        ActionButton { theme: root.theme; kind: "quiet"; iconName: "user"; selected: controller.mini_visible; tip: (controller.mini_visible ? "Hide" : "Show") + " Zero's mini body"; onClicked: controller.toggle_mini_visible() }
        ActionButton { theme: root.theme; kind: "quiet"; iconName: "settings"; selected: controller.active_sidebar_view === "settings"; tip: "Settings (Ctrl+,)"; onClicked: controller.set_sidebar_view("settings") }
        ActionButton { theme: root.theme; kind: "quiet"; iconName: "panel-right"; selected: controller.inspector_open; tip: "Run settings (Ctrl+I)"; onClicked: controller.toggle_inspector() }
    }
}

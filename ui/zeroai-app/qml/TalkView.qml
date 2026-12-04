import QtQuick
import QtQuick.Layouts

/**
 * Talk mode (version 2): voice conversation with Zero in French and English (AG-17, AG-18)
 * arrives with the voice service (P3); the page says so and keeps its controls disabled.
 */
PageFrame {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller

    title: "Talk"
    summary: "Speak with Zero in French or English, with one voice."
    icon: "mic"

    Card {
        theme: root.theme
        Layout.fillWidth: true
        Layout.fillHeight: true
        icon: "mic"
        title: "Voice"
        stage: "P3"
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 120
            Rectangle {
                anchors.centerIn: parent
                width: 96; height: 96; radius: 48
                color: theme.bgSubcard
                border.width: 1
                border.color: theme.borderMedium
                Icon { anchors.centerIn: parent; name: "mic"; size: 40; color: theme.inkDim }
            }
        }
        Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
               text: "Zero listens and answers aloud once the voice service runs. Other languages are ignored." }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: theme.gap
            ActionButton { theme: root.theme; kind: "primary"; iconName: "mic"; text: "Start talking"; stage: "P3" }
            ActionButton { theme: root.theme; iconName: "volume"; text: "Dictate into chat"; stage: "P3" }
        }
    }
}

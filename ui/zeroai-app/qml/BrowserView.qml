import QtQuick
import QtQuick.Layouts

/**
 * Browser mode (version 2): Zero's isolated browser (its own micro-VM, pages treated as
 * untrusted, Take Over and Stop) arrives in P5; until then the button opens Firefox, the
 * owner's normal browser, and says so.
 */
PageFrame {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** True when Firefox is installed. */
    readonly property bool hasFirefox: controller.installed_apps.split(",").indexOf("firefox") >= 0

    title: "Browser"
    summary: "Zero browses in an isolated browser you can watch and take over."
    icon: "globe"
    actions: ActionButton {
        theme: root.theme
        kind: "primary"
        iconName: "external-link"
        text: root.hasFirefox ? "Open Firefox" : "Firefox not installed"
        enabled: root.hasFirefox
        onClicked: controller.launch_external_app("firefox")
    }

    Card {
        theme: root.theme
        Layout.fillWidth: true
        Layout.fillHeight: true
        icon: "monitor"
        title: "Zero's isolated browser"
        stage: "P5"
        Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
               text: "It runs in its own small virtual machine with no access to your files. Its page shows here live, with Take Over and Stop." }
        Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkMuted; font.pixelSize: theme.fontSmall
               text: "Open Firefox opens your normal browser, not the isolated one." }
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 120
            radius: theme.radiusSmall
            color: theme.bgSubcard
            border.width: 1
            border.color: theme.borderSubtle
            Text { anchors.centerIn: parent; text: "No browser session"; color: theme.inkDim; font.pixelSize: theme.fontBody }
        }
        RowLayout {
            spacing: theme.gap
            ActionButton { theme: root.theme; iconName: "user"; text: "Take Over"; stage: "P5" }
            ActionButton { theme: root.theme; kind: "danger"; iconName: "stop"; text: "Stop"; stage: "P5" }
        }
    }
}

import QtQuick
import QtQuick.Layouts

/**
 * Studio mode (version 2): five kinds of output (Artifact, Image, Video, Sound, Apps). Each
 * shows what Zero will make there and when, and opens today's real tool for it: ONLYOFFICE
 * for documents, Artcraft for images and video (the Creative Space's suite).
 */
PageFrame {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Keys of the installed companion applications. */
    readonly property var installed: controller.installed_apps.split(",").filter(k => k.length > 0)
    /** The sub-modes: key, label, icon, what Zero makes, its phase, and today's tool. */
    readonly property var kinds: [
        { key: "artifact", label: "Artifact", icon: "file", stage: "P5", tool: "onlyoffice", toolLabel: "ONLYOFFICE",
          text: "Documents, notes, code and diagrams Zero writes, shown here and exported to ONLYOFFICE." },
        { key: "image", label: "Image", icon: "image", stage: "P5", tool: "artcraft", toolLabel: "Artcraft",
          text: "Images made in the cloud within your budget, then edited on this computer." },
        { key: "video", label: "Video", icon: "film", stage: "P5", tool: "artcraft", toolLabel: "Artcraft",
          text: "Video timelines cut and encoded on the Intel GPU, so the NVIDIA GPU can sleep." },
        { key: "sound", label: "Sound", icon: "volume", stage: "P3", tool: "", toolLabel: "",
          text: "Voice clips in Zero's voice, French or English." },
        { key: "apps", label: "Apps", icon: "grid", stage: "P5", tool: "", toolLabel: "",
          text: "Small single-purpose apps Zero builds for you." }
    ]
    /** The current sub-mode's entry. */
    readonly property var current: kinds.find(k => k.key === controller.active_studio_submode) || kinds[0]

    title: "Studio"
    summary: "Everything Zero makes for you: documents, images, video, sound and small apps."
    icon: "layers"

    /* Sub-mode tabs. */
    Rectangle {
        Layout.preferredHeight: 36
        Layout.preferredWidth: tabs.implicitWidth + 6
        radius: theme.radiusSmall + 2
        color: theme.bgSubcard
        Row {
            id: tabs
            anchors.centerIn: parent
            spacing: 2
            Repeater {
                model: root.kinds
                delegate: ActionButton {
                    required property var modelData
                    theme: root.theme
                    kind: "quiet"
                    implicitHeight: 30
                    iconName: modelData.icon
                    text: modelData.label
                    selected: controller.active_studio_submode === modelData.key
                    onClicked: controller.set_studio_submode(modelData.key)
                }
            }
        }
    }

    Card {
        theme: root.theme
        Layout.fillWidth: true
        Layout.fillHeight: true
        icon: root.current.icon
        title: root.current.label
        stage: root.current.stage
        Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody; text: root.current.text }
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: theme.radiusSmall
            color: theme.bgSubcard
            border.width: 1
            border.color: theme.borderSubtle
            Text {
                anchors.centerIn: parent
                text: "Nothing created yet"
                color: theme.inkDim
                font.pixelSize: theme.fontBody
            }
        }
        RowLayout {
            visible: root.current.tool !== ""
            spacing: theme.gap
            Text { text: "Today:"; color: theme.inkMuted; font.pixelSize: theme.fontBody }
            ActionButton {
                theme: root.theme
                iconName: "external-link"
                text: root.installed.indexOf(root.current.tool) >= 0 ? "Open " + root.current.toolLabel : root.current.toolLabel + " not installed"
                enabled: root.installed.indexOf(root.current.tool) >= 0
                onClicked: controller.launch_external_app(root.current.tool)
            }
        }
    }
}

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * The artifact panel (version 2), beside the chat as in Claude: the open artifact with
 * Preview and Code tabs (Markdown rendered or shown as source; code and text in monospace;
 * images fitted), its version (versions come with Zero's core, P2), Copy, Open in its own
 * application, and Close. The file is read once, at most 1 MiB, and never modified.
 */
Rectangle {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Shared Theme palette object. */
    required property var theme
    /** The session's artifacts. */
    required property var artifacts

    /** The open artifact. */
    readonly property var art: artifacts.open
    /** "preview" or "code". */
    property string tab: "preview"

    color: theme.bgTree

    /* Hidden editor used only to put text on the clipboard. */
    TextEdit { id: clip; visible: false }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        /* Title bar. */
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            Layout.leftMargin: 14
            Layout.rightMargin: 8
            spacing: 8
            Icon {
                name: root.art && root.art.kind === "image" ? "image" : root.art && root.art.kind === "code" ? "code" : "file"
                size: 16
                color: theme.accentInk
            }
            ColumnLayout {
                spacing: 0
                Layout.fillWidth: true
                Text { text: root.art ? root.art.name : ""; color: theme.inkPrimary; font.pixelSize: theme.fontBody + 1; font.weight: Font.DemiBold; elide: Text.ElideMiddle; Layout.fillWidth: true }
                Text { text: root.art ? (root.art.kind === "markdown" ? "Document" : root.art.kind === "code" ? "Code" : root.art.kind === "image" ? "Image" : "Text") + " · opened from this computer" : ""; color: theme.inkMuted; font.pixelSize: theme.fontSmall }
            }
            /* Preview / Code. */
            Rectangle {
                visible: root.art && root.art.kind === "markdown"
                Layout.preferredHeight: 30
                Layout.preferredWidth: tabRow.implicitWidth + 4
                radius: theme.radiusSmall
                color: theme.bgSubcard
                Row {
                    id: tabRow
                    anchors.centerIn: parent
                    spacing: 2
                    ActionButton { theme: root.theme; kind: "quiet"; implicitHeight: 26; text: "Preview"; selected: root.tab === "preview"; onClicked: root.tab = "preview" }
                    ActionButton { theme: root.theme; kind: "quiet"; implicitHeight: 26; text: "Code"; selected: root.tab === "code"; onClicked: root.tab = "code" }
                }
            }
            ActionButton { theme: root.theme; kind: "quiet"; text: "v1"; tip: "Versions"; stage: "P2"; implicitHeight: 28 }
            ActionButton {
                theme: root.theme
                kind: "quiet"
                text: "Copy"
                tip: "Copy the text"
                visible: root.art && root.art.kind !== "image"
                onClicked: { clip.text = root.art.text; clip.selectAll(); clip.copy(); controller.composer_notice = "Copied " + root.art.name + "."; }
            }
            ActionButton { theme: root.theme; kind: "quiet"; iconName: "external-link"; tip: "Open in its application"; onClicked: Qt.openUrlExternally(root.art.url) }
            ActionButton { theme: root.theme; kind: "quiet"; iconName: "x"; tip: "Close the artifact"; onClicked: root.artifacts.current = -1 }
        }
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: theme.borderSubtle }

        /* Body. */
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Image {
                visible: root.art && root.art.kind === "image"
                anchors.fill: parent
                anchors.margins: 16
                source: root.art && root.art.kind === "image" ? root.art.url : ""
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }

            ScrollView {
                visible: root.art && root.art.kind !== "image"
                anchors.fill: parent
                anchors.margins: 2
                clip: true
                TextArea {
                    readOnly: true
                    selectByMouse: true
                    wrapMode: root.art && root.art.kind === "code" ? TextEdit.NoWrap : TextEdit.Wrap
                    leftPadding: 18
                    rightPadding: 18
                    topPadding: 14
                    textFormat: root.art && root.art.kind === "markdown" && root.tab === "preview" ? TextEdit.MarkdownText : TextEdit.PlainText
                    font.family: root.art && (root.art.kind === "code" || root.tab === "code") ? theme.fontMono : Qt.application.font.family
                    font.pixelSize: theme.fontBody
                    color: theme.inkPrimary
                    text: root.art ? root.art.text : ""
                    background: null
                }
            }
        }
    }
}

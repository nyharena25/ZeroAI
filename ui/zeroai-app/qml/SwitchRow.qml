import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * A setting with a switch (AI Studio "Tools" style). A setting whose feature is not built yet
 * sets `stage`: the switch is off and disabled and a Coming soon badge names the phase.
 */
RowLayout {
    id: row

    /** Shared Theme palette object. */
    required property var theme
    /** Name of the setting. */
    property string label
    /** Muted line under the name. */
    property string help: ""
    /** Phase of a feature not built yet. */
    property string stage: ""
    /** Current state. */
    property bool checked: false
    /** Emitted when the owner flips the switch. */
    signal toggled(bool on)

    Layout.fillWidth: true
    spacing: 8
    ColumnLayout {
        spacing: 1
        Layout.fillWidth: true
        Text { text: row.label; color: row.stage === "" ? theme.inkPrimary : theme.inkSecondary; font.pixelSize: theme.fontBody + 1; Layout.fillWidth: true; elide: Text.ElideRight }
        Text { visible: row.help !== ""; text: row.help; color: theme.inkMuted; font.pixelSize: theme.fontSmall; wrapMode: Text.WordWrap; Layout.fillWidth: true }
    }
    StageBadge { theme: row.theme; stage: row.stage; compact: true; visible: row.stage !== "" }
    Switch {
        id: sw
        enabled: row.stage === ""
        checked: row.stage === "" && row.checked
        onToggled: row.toggled(checked)
        indicator: Rectangle {
            implicitWidth: 40
            implicitHeight: 22
            x: sw.leftPadding
            y: parent.height / 2 - height / 2
            radius: 11
            color: sw.checked ? theme.accent : theme.bgGhost
            border.width: 1
            border.color: sw.checked ? theme.accent : theme.borderMedium
            opacity: sw.enabled ? 1 : 0.5
            Rectangle {
                x: sw.checked ? parent.width - width - 3 : 3
                y: 3
                width: 16; height: 16; radius: 8
                color: sw.checked ? "#ffffff" : theme.inkMuted
                Behavior on x { NumberAnimation { duration: 120 } }
            }
        }
    }
}

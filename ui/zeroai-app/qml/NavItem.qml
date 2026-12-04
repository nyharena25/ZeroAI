import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * A row of the sidebar: icon, label, optional trailing text and a selected state.
 */
ItemDelegate {
    id: item

    /** Shared Theme palette object. */
    required property var theme
    /** Icon name (Icon.qml keys). */
    property string iconName: ""
    /** Trailing muted text (a shortcut or a count). */
    property string trailing: ""
    /** Phase of a part not built yet; shown as a small badge. */
    property string stage: ""
    /** True when this row is the current view. */
    property bool selected: false

    Layout.fillWidth: true
    implicitHeight: 32
    padding: 0
    leftPadding: 10
    rightPadding: 8
    hoverEnabled: true

    background: Rectangle {
        radius: theme.radiusSmall
        color: item.selected ? theme.accentSoft : item.hovered ? theme.bgGhost : "transparent"
    }
    contentItem: RowLayout {
        spacing: 10
        Icon { name: item.iconName; size: 16; color: item.selected ? theme.accentInk : theme.inkSecondary }
        Text {
            text: item.text
            color: item.selected ? theme.accentInk : theme.inkPrimary
            font.pixelSize: theme.fontBody
            font.weight: item.selected ? Font.DemiBold : Font.Normal
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
        StageBadge { theme: item.theme; stage: item.stage; compact: true; visible: item.stage !== "" }
        Text { visible: item.trailing !== ""; text: item.trailing; color: theme.inkDim; font.pixelSize: theme.fontSmall; font.family: theme.fontMono }
    }
}

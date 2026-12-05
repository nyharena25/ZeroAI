import QtQuick
import QtQuick.Layouts

/**
 * A ZeroAI card: the one surface every block of the window uses (zeroai-app version 2).
 * Optional header with an icon, a title, a muted subtitle, a stage badge and actions;
 * body items go in the default slot and are laid out in a column.
 */
Rectangle {
    id: card

    /** Shared Theme palette object. */
    required property var theme
    /** Title in the header; no header when empty. */
    property string title: ""
    /** Muted text after the title. */
    property string subtitle: ""
    /** Icon name of the header (Icon.qml keys). */
    property string icon: ""
    /** Stage shown as a "Coming soon" badge in the header ("P3", "P5", ...); none when empty. */
    property string stage: ""
    /** Accent of the icon and of the border when highlighted. */
    property color accent: theme.accent
    /** True to draw the card with an accent border and tint (important data). */
    property bool highlight: false
    /** Body items, laid out in a column. */
    default property alias content: body.data
    /** Items at the right of the header. */
    property alias actions: actionRow.data
    /** Spacing between body items. */
    property alias spacing: body.spacing

    implicitHeight: col.implicitHeight + theme.pad * 2
    radius: theme.radius
    color: highlight ? Qt.tint(theme.bgSurface, Qt.alpha(accent, 0.07)) : theme.bgSurface
    border.width: 1
    border.color: highlight ? Qt.alpha(accent, 0.45) : theme.borderSubtle

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.margins: theme.pad
        spacing: 10

        RowLayout {
            visible: card.title !== ""
            Layout.fillWidth: true
            Layout.fillHeight: false
            spacing: 8
            Rectangle {
                visible: card.icon !== ""
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                radius: 7
                color: Qt.alpha(card.accent, 0.16)
                Icon { anchors.centerIn: parent; name: card.icon; size: 14; color: card.accent }
            }
            Text {
                text: card.title
                color: theme.inkPrimary
                font.pixelSize: theme.fontTitle
                font.weight: Font.DemiBold
            }
            Text {
                text: card.subtitle
                visible: text !== ""
                color: theme.inkMuted
                font.pixelSize: theme.fontSmall
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Item { visible: card.subtitle === ""; Layout.fillWidth: true }
            StageBadge { theme: card.theme; stage: card.stage; visible: card.stage !== "" }
            RowLayout { id: actionRow; spacing: 4; Layout.fillWidth: false }
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
        }
    }
}

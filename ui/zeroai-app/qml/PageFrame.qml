import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Frame of every mode and sidebar page (version 2): a flat header (icon, title, one line saying
 * what the page is for, optional actions) over a scrolling body of cards.
 */
Rectangle {
    id: page

    /** Shared Theme palette object. */
    required property var theme
    /** Title of the page. */
    property string title
    /** One line: what this page is for. */
    property string summary: ""
    /** Icon name (Icon.qml keys). */
    property string icon: ""
    /** Body items (cards), laid out in a column. */
    default property alias content: body.data
    /** Items at the right of the header. */
    property alias actions: actionRow.data

    color: "transparent"

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: 4
            spacing: 12
            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: 10
                color: theme.accentSoft
                Icon { anchors.centerIn: parent; name: page.icon; size: 18; color: theme.accentInk }
            }
            ColumnLayout {
                spacing: 1
                Layout.fillWidth: true
                Text { text: page.title; color: theme.inkPrimary; font.pixelSize: 18; font.weight: Font.Bold }
                Text { visible: text !== ""; text: page.summary; color: theme.inkMuted; font.pixelSize: theme.fontBody; elide: Text.ElideRight; Layout.fillWidth: true }
            }
            RowLayout { id: actionRow; spacing: theme.gap; Layout.fillWidth: false }
        }

        Flickable {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: body.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            /* At least the visible height, so a card with Layout.fillHeight reaches the bottom. */
            ColumnLayout {
                id: body
                width: scroll.width
                height: Math.max(implicitHeight, scroll.height)
                spacing: theme.gap
            }
        }
    }
}

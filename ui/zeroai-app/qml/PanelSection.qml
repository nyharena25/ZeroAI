import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * A flat section of a side panel (version 2, after Google AI Studio's run settings): a small
 * title, an optional trailing action, its rows, and a hairline under it. It can be collapsed.
 */
ColumnLayout {
    id: sec

    /** Shared Theme palette object. */
    required property var theme
    /** Title of the section. */
    property string title
    /** Phase badge after the title when the whole section is not built yet. */
    property string stage: ""
    /** True when the title collapses and expands the section. */
    property bool collapsible: false
    /** True while the rows are shown. */
    property bool expanded: true
    /** Rows of the section. */
    default property alias content: rows.data
    /** Items at the right of the title. */
    property alias actions: actionRow.data

    Layout.fillWidth: true
    spacing: 10

    RowLayout {
        Layout.fillWidth: true
        spacing: 8
        Text {
            text: sec.title
            color: theme.inkMuted
            font.pixelSize: theme.fontBody
            font.weight: Font.DemiBold
        }
        StageBadge { theme: sec.theme; stage: sec.stage; visible: sec.stage !== "" }
        Item { Layout.fillWidth: true }
        RowLayout { id: actionRow; spacing: 4; Layout.fillWidth: false }
        Icon {
            visible: sec.collapsible
            name: "chevron-right"
            size: 14
            color: theme.inkMuted
            rotation: sec.expanded ? 90 : 0
            Behavior on rotation { NumberAnimation { duration: 120 } }
        }
        TapHandler { enabled: sec.collapsible; onTapped: sec.expanded = !sec.expanded }
    }
    ColumnLayout {
        id: rows
        visible: sec.expanded
        Layout.fillWidth: true
        spacing: 10
    }
    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; Layout.topMargin: 6; color: theme.borderSubtle }
}

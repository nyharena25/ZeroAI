import QtQuick

/**
 * "Coming soon" badge naming the phase a part arrives in (P2 core, P3 voice and body,
 * P5 autonomous tasks and cloud, "after v1"); used wherever a part is not built yet.
 */
Rectangle {
    id: badge

    /** Shared Theme palette object. */
    required property var theme
    /** Phase the part arrives in, e.g. "P2"; shown as "Coming soon · P2". */
    property string stage: ""
    /** Shorter text: only the phase. */
    property bool compact: false

    implicitWidth: label.implicitWidth + 14
    implicitHeight: 20
    radius: 10
    color: theme.amberSoft
    border.width: 1
    border.color: Qt.alpha(theme.amber, 0.35)

    Text {
        id: label
        anchors.centerIn: parent
        text: badge.compact ? badge.stage : (badge.stage.startsWith("after") ? "Coming " + badge.stage : "Coming soon · " + badge.stage)
        color: theme.amber
        font.pixelSize: theme.fontLabel
        font.weight: Font.DemiBold
    }
}

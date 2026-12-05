import QtQuick
import QtQuick.Controls

/**
 * The one button of zeroai-app. Kinds: "primary" (accent fill), "ghost" (outline),
 * "quiet" (no frame until hovered) and "danger" (rose). A button whose part is not built
 * yet sets `stage`: it stays visible, is disabled and its tooltip names the phase.
 */
Button {
    id: btn

    /** Shared Theme palette object. */
    required property var theme
    /** Icon name (Icon.qml keys); none when empty. */
    property string iconName: ""
    /** "primary", "ghost", "quiet" or "danger". */
    property string kind: "ghost"
    /** Phase of a part not built yet ("P3"); disables the button. */
    property string stage: ""
    /** Tooltip text; the stage is appended when set. */
    property string tip: ""
    /** True to show only the icon. */
    property bool iconOnly: text === ""
    /** True while the button marks the current choice (tabs, segmented choices). */
    property bool selected: false

    enabled: stage === ""
    opacity: enabled ? 1 : 0.5
    implicitHeight: theme.control
    implicitWidth: iconOnly ? theme.control : row.implicitWidth + 20
    hoverEnabled: true
    focusPolicy: Qt.TabFocus
    ToolTip.visible: hovered && (tip !== "" || stage !== "")
    ToolTip.delay: 400
    ToolTip.text: tip + (stage !== "" ? (tip !== "" ? " · " : "") + "Coming soon · " + stage : "")

    /** Text and icon colour for the current kind and state. */
    readonly property color ink: kind === "primary" ? "#ffffff"
        : kind === "danger" ? theme.rose
        : selected ? theme.accentInk
        : enabled ? theme.inkPrimary : theme.inkDim

    background: Rectangle {
        radius: theme.radiusSmall
        color: btn.kind === "primary" ? (btn.down ? Qt.darker(theme.accent, 1.15) : btn.hovered ? Qt.lighter(theme.accent, 1.08) : theme.accent)
            : btn.kind === "danger" ? (btn.hovered ? theme.roseSoft : Qt.alpha(theme.rose, 0.08))
            : btn.selected ? theme.accentSoft
            : btn.hovered && btn.enabled ? theme.bgGhost : "transparent"
        border.width: btn.kind === "ghost" || btn.kind === "danger" ? 1 : 0
        border.color: btn.kind === "danger" ? Qt.alpha(theme.rose, 0.4)
            : btn.selected ? theme.borderActive : theme.borderMedium
    }
    contentItem: Item {
        implicitWidth: row.implicitWidth
        implicitHeight: row.implicitHeight
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 6
            Icon { visible: btn.iconName !== ""; name: btn.iconName; size: 15; color: btn.ink; anchors.verticalCenter: parent.verticalCenter }
            Text {
                visible: !btn.iconOnly
                text: btn.text
                color: btn.ink
                font.pixelSize: btn.theme.fontBody
                font.weight: btn.kind === "primary" || btn.selected ? Font.DemiBold : Font.Normal
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}

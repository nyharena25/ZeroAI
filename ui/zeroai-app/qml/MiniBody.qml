import QtQuick
import QtQuick.Controls

/**
 * Zero's mini body inside zeroai-app (AG-37, AG-71; version 2): the chibi frame standing over
 * the view, bottom right, with her state under it ("Zero · Standby"). Frames come from the
 * private layer (/usr/share/zeroai/avatar/mini/) or, before it is installed, from
 * ~/.local/share/zeroai/avatar/mini/; without them the Zero mark stands in (V-ZA03).
 * Drag to move (the place is kept), double-click to return to the corner. Expressions and
 * talking frames arrive with the body (P3).
 */
Item {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Shared Theme palette object. */
    required property var theme

    /** Zero's state word under the body. */
    readonly property string stateWord: controller.emergency_stopped ? "Stopped" : controller.core_connected ? "Ready" : "Standby"

    width: 132
    height: 176
    visible: controller.mini_visible
    z: 10

    /** Places the body from its normalized position inside the parent. */
    function syncFromNormalized() {
        if (!parent || parent.width <= width || parent.height <= height) return;
        x = Math.round(controller.mini_x * (parent.width - width));
        y = Math.round(controller.mini_y * (parent.height - height));
    }

    Component.onCompleted: syncFromNormalized()
    Connections {
        target: root.parent
        function onWidthChanged() { root.syncFromNormalized() }
        function onHeightChanged() { root.syncFromNormalized() }
    }
    Connections {
        target: controller
        function onMini_xChanged() { if (!drag.drag.active) root.syncFromNormalized() }
        function onMini_yChanged() { if (!drag.drag.active) root.syncFromNormalized() }
    }

    /* Soft shadow on the floor. */
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: body.y + body.height - 10
        width: 70
        height: 12
        radius: 6
        color: Qt.alpha("#000000", 0.25)
    }

    Image {
        id: body
        visible: controller.has_private_mini_art
        source: controller.mini_frame_path
        width: parent.width
        height: parent.height - 30
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        /* A slow breath while she waits. */
        SequentialAnimation on y {
            running: root.visible
            loops: Animation.Infinite
            NumberAnimation { from: 0; to: -3; duration: 1800; easing.type: Easing.InOutSine }
            NumberAnimation { from: -3; to: 0; duration: 1800; easing.type: Easing.InOutSine }
        }
    }

    /* Stand-in when no frame is installed. */
    Rectangle {
        visible: !controller.has_private_mini_art
        anchors.horizontalCenter: parent.horizontalCenter
        y: 40
        width: 84
        height: 84
        radius: 42
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#6d28d9" }
            GradientStop { position: 1; color: "#2563eb" }
        }
        Icon { anchors.centerIn: parent; name: "zero-mark"; size: 40; color: "#ffffff" }
    }

    /* Her state. */
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        height: 24
        width: label.implicitWidth + 26
        radius: 12
        color: theme.bgElevated
        border.width: 1
        border.color: theme.borderMedium
        Row {
            id: label
            anchors.centerIn: parent
            spacing: 6
            Rectangle {
                width: 7; height: 7; radius: 3.5
                anchors.verticalCenter: parent.verticalCenter
                color: controller.emergency_stopped ? theme.rose : controller.core_connected ? theme.emerald : theme.amber
            }
            Text { text: "Zero · " + root.stateWord; color: theme.inkPrimary; font.pixelSize: theme.fontSmall; font.weight: Font.DemiBold }
        }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: drag.drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        drag.target: root
        drag.minimumX: 0
        drag.minimumY: 0
        drag.maximumX: root.parent ? root.parent.width - root.width : 0
        drag.maximumY: root.parent ? root.parent.height - root.height : 0
        onReleased: {
            if (!root.parent) return;
            const w = root.parent.width - root.width;
            const h = root.parent.height - root.height;
            controller.set_mini_position(w > 0 ? root.x / w : 0.99, h > 0 ? root.y / h : 0.80);
        }
        onDoubleClicked: controller.reset_mini_position()
        ToolTip.visible: containsMouse && !drag.drag.active
        ToolTip.delay: 700
        ToolTip.text: "Zero's mini body · drag to move, double-click to return to the corner"
    }
}

import QtQuick
import QtQuick.Controls
import QtQuick3D
import QtCore

/**
 * Zero's mini body inside zeroai-app (AG-37, AG-71; version 2, OS-259): her body standing over
 * the view, bottom right, with her state under it ("Zero · Standby"). First choice is her own
 * VRM model, converted by zeroos-shell's install (zeroos-gen avatar, balsam) into
 * ~/.local/share/zeroos/avatar/ZeroAvatar.qml and drawn here in a small Qt Quick 3D view with her
 * arms down and a slow breath, as on the Home stage. Without it, the chibi frame from the private
 * layer (/usr/share/zeroai/avatar/mini/) or ~/.local/share/zeroai/avatar/mini/; without that,
 * the Zero mark (V-ZA03). The 3D view renders only while the surface is shown.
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

    /** The converted VRM model, when zeroos-shell's install made it. */
    readonly property url avatarUrl: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/zeroos/avatar/ZeroAvatar.qml"
    /** True once the 3D body is loaded. */
    readonly property bool has3d: avatar.status === Loader3D.Ready
    /** Seconds since start, for the breath. */
    property real clock: 0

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

    /* Her VRM body, standing with her arms down; the camera frames her whole height. */
    View3D {
        id: view3d
        visible: root.has3d
        width: parent.width
        height: parent.height - 30
        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Transparent
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.Medium
        }
        PerspectiveCamera { position: Qt.vector3d(0, 0.86, 3.3); fieldOfView: 30; clipNear: 0.1 }
        DirectionalLight { eulerRotation.x: -30; eulerRotation.y: -20; brightness: 1.4 }
        DirectionalLight { eulerRotation.x: -10; eulerRotation.y: 160; brightness: 0.4; color: "#8b5cf6" }
        Node {
            eulerRotation.y: -12
            Loader3D {
                id: avatar
                source: root.visible ? root.avatarUrl : ""
                onStatusChanged: if (status === Loader3D.Ready) root.pose()
            }
        }
    }
    FrameAnimation {
        running: root.visible && root.has3d
        onTriggered: { root.clock += frameTime; root.pose(); }
    }

    /** Arms down from the model's T-pose, and a slow breath (same joint axes as the Home stage). */
    function pose() {
        const body = avatar.item;
        if (!body || body.pose_L_UpperArm === undefined) return;
        const breath = Math.sin(root.clock * 1.7);
        body.pose_L_UpperArm = Qt.vector3d(-72 + breath * 1.5, 0, 0);
        body.pose_R_UpperArm = Qt.vector3d(-72 + breath * 1.5, 0, 0);
        body.pose_C_Chest = Qt.vector3d(breath * 1.2, 0, 0);
    }

    Image {
        id: body
        visible: !root.has3d && controller.has_private_mini_art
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
        visible: !root.has3d && !controller.has_private_mini_art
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

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

/**
 * Chat mode (version 2; after Google AI Studio's playground): a calm welcome with suggestions
 * that each open their exact mode, one line on Zero's state, and the composer with its chips
 * (attach, voice, tools, model). Until Zero's core runs (P2) a message is not sent and the
 * notice says why; an attached file can be opened as an artifact beside the chat.
 */
Item {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Shared Theme palette object. */
    required property var theme
    /** The session's artifacts. */
    required property var artifacts

    /** Suggestions: text and what they open. */
    readonly property var suggestions: [
        { text: "Write and review code with Zero in its own worktree", act: "mode:code" },
        { text: "Draft a document and open it in ONLYOFFICE", act: "studio:artifact" },
        { text: "Create an image, then refine it in Artcraft", act: "studio:image" },
        { text: "Let Zero browse in its isolated browser while you watch", act: "mode:browser" },
        { text: "Talk with Zero in French or English", act: "mode:talk" }
    ]
    /** Attached file URLs/paths, one per line in the controller. */
    readonly property var attachments: controller.attached_paths.split("\n").filter(p => p.length > 0)

    /** Runs a suggestion ("mode:<key>" or "studio:<submode>"). */
    function run(act) {
        const parts = act.split(":");
        if (parts[0] === "studio") controller.set_studio_submode(parts[1]);
        else controller.set_mode(parts[1]);
    }

    /** Sends the composer's text (steer) or queues it. */
    function send(steer) {
        if (input.text.trim().length === 0) return;
        controller.submit_composer(input.text, steer);
        input.text = "";
    }

    FileDialog {
        id: attachDialog
        title: "Attach files for Zero"
        fileMode: FileDialog.OpenFiles
        onAccepted: { for (const f of selectedFiles) controller.add_attachment(String(f)); }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 32
        anchors.rightMargin: 32
        anchors.bottomMargin: 16
        spacing: 0

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, (parent.width - width) / 2)
                width: Math.min(parent.width, 820)
                spacing: 8

                Text { text: "Bonjour, " + controller.display_name; color: theme.inkPrimary; font.pixelSize: 32; font.weight: Font.DemiBold }
                Text {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 18
                    text: "Ask, plan and build with Zero, on this computer. Start with a message or pick a mode."
                    color: theme.inkMuted
                    font.pixelSize: theme.fontTitle + 2
                    wrapMode: Text.WordWrap
                }
                Repeater {
                    model: root.suggestions
                    delegate: Button {
                        id: sug
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 40
                        hoverEnabled: true
                        onClicked: root.run(modelData.act)
                        background: Rectangle { radius: theme.radiusSmall; color: sug.hovered ? theme.bgGhost : "transparent" }
                        contentItem: RowLayout {
                            spacing: 10
                            Text { text: sug.modelData.text; color: theme.inkPrimary; font.pixelSize: theme.fontTitle + 1; Layout.fillWidth: true; elide: Text.ElideRight }
                            Icon { visible: sug.hovered; name: "chevron-right"; size: 14; color: theme.inkMuted }
                        }
                    }
                }
                RowLayout {
                    Layout.topMargin: 18
                    spacing: 8
                    Icon { name: "bot"; size: 15; color: controller.core_connected ? theme.emerald : theme.amber }
                    Text {
                        text: controller.core_connected ? "Zero's core is connected." : "Zero can't answer yet: its core is not running."
                        color: theme.inkSecondary
                        font.pixelSize: theme.fontBody
                    }
                    StageBadge { theme: root.theme; stage: "P2"; visible: !controller.core_connected }
                }
            }
        }

        /* Composer. */
        Rectangle {
            Layout.fillWidth: true
            Layout.maximumWidth: 980
            Layout.alignment: Qt.AlignHCenter
            implicitHeight: compCol.implicitHeight + 20
            radius: 16
            color: theme.bgSurface
            border.width: 1
            border.color: input.activeFocus ? theme.borderActive : theme.borderMedium

            ColumnLayout {
                id: compCol
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                Flow {
                    visible: root.attachments.length > 0
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: root.attachments
                        delegate: Rectangle {
                            id: chip
                            required property string modelData
                            height: 28
                            width: chipRow.implicitWidth + 18
                            radius: 14
                            color: theme.bgSubcard
                            border.width: 1
                            border.color: theme.borderSubtle
                            Row {
                                id: chipRow
                                anchors.centerIn: parent
                                spacing: 6
                                Icon { name: "file"; size: 12; color: theme.inkMuted; anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    text: decodeURIComponent(chip.modelData.split("/").pop())
                                    color: theme.inkPrimary
                                    font.pixelSize: theme.fontSmall
                                    font.underline: chipMouse.containsMouse
                                    anchors.verticalCenter: parent.verticalCenter
                                    MouseArea {
                                        id: chipMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            const url = chip.modelData.startsWith("file://") ? chip.modelData : "file://" + chip.modelData;
                                            if (!root.artifacts.addFile(url)) controller.composer_notice = "This file can't be shown (text over 1 MiB or not UTF-8).";
                                        }
                                    }
                                }
                                MouseArea {
                                    width: 14; height: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: controller.remove_attachment(chip.modelData)
                                    Icon { anchors.centerIn: parent; name: "x"; size: 10; color: theme.inkMuted }
                                }
                            }
                        }
                    }
                }

                TextArea {
                    id: input
                    Layout.fillWidth: true
                    Layout.minimumHeight: 48
                    wrapMode: TextEdit.Wrap
                    placeholderText: "Ask Zero anything, or type / for commands"
                    placeholderTextColor: theme.inkDim
                    color: theme.inkPrimary
                    font.pixelSize: theme.fontTitle + 1
                    background: null
                    Keys.onReturnPressed: event => {
                        if (event.modifiers & Qt.ShiftModifier) { event.accepted = false; return; }
                        root.send(true);
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    ActionButton { theme: root.theme; iconName: "plus"; tip: "Attach files"; onClicked: attachDialog.open() }
                    ActionButton { theme: root.theme; iconName: "mic"; tip: "Talk (opens Talk)"; onClicked: controller.set_mode("talk") }
                    ActionButton { theme: root.theme; iconName: "grid"; text: "Tools"; tip: "Tools Zero may use"; onClicked: controller.set_sidebar_view("tools") }
                    ActionButton {
                        theme: root.theme
                        iconName: "cpu"
                        text: "Qwen3.5-9B · " + (controller.routing_policy === "local" ? "Local only" : controller.routing_policy === "cloud_fallback" ? "Cloud fallback" : "Auto")
                        tip: "Model and routing (Run settings)"
                        onClicked: if (!controller.inspector_open) controller.toggle_inspector()
                    }
                    Item { Layout.fillWidth: true }
                    ActionButton { theme: root.theme; kind: "quiet"; iconName: "list-plus"; text: "Queue"; tip: "Send after the current task"; enabled: input.text.trim().length > 0; onClicked: root.send(false) }
                    ActionButton { theme: root.theme; kind: "primary"; iconName: "send"; text: "Send  ↵"; enabled: input.text.trim().length > 0; onClicked: root.send(true) }
                }
            }
        }
    }
}

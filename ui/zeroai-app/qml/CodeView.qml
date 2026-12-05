import QtQuick
import QtQuick.Layouts

/**
 * Code mode (version 2): opens VS Code and Konsole now; Zero's coding work (task plan, diff
 * review in an isolated worktree, sandboxed checks) arrives with autonomous tasks (P5).
 */
PageFrame {
    id: root

    /** Controller instance provided by Main.qml. */
    required property var controller
    /** Keys of the installed companion applications. */
    readonly property var installed: controller.installed_apps.split(",").filter(k => k.length > 0)

    title: "Code"
    summary: "Your editor and terminal, and Zero's coding tasks in isolated worktrees."
    icon: "code"
    actions: [
        ActionButton {
            theme: root.theme
            kind: "primary"
            iconName: "code"
            text: root.installed.indexOf("code") >= 0 ? "Open VS Code" : "VS Code not installed"
            enabled: root.installed.indexOf("code") >= 0
            onClicked: controller.launch_external_app("code")
        },
        ActionButton {
            theme: root.theme
            iconName: "terminal"
            text: root.installed.indexOf("konsole") >= 0 ? "Open Konsole" : "Konsole not installed"
            enabled: root.installed.indexOf("konsole") >= 0
            onClicked: controller.launch_external_app("konsole")
        }
    ]

    GridLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: width > 900 ? 3 : 1
        columnSpacing: theme.gap
        rowSpacing: theme.gap

        Card {
            theme: root.theme
            Layout.fillWidth: true
            Layout.fillHeight: true
            icon: "list-plus"
            title: "Task plan"
            stage: "P5"
            Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                   text: "Zero's steps for a coding task, with a checkpoint after each one." }
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 80
                radius: theme.radiusSmall
                color: theme.bgSubcard
                border.width: 1
                border.color: theme.borderSubtle
                Text { anchors.centerIn: parent; text: "No plan yet"; color: theme.inkDim; font.pixelSize: theme.fontBody }
            }
        }
        Card {
            theme: root.theme
            Layout.fillWidth: true
            Layout.fillHeight: true
            icon: "git-branch"
            title: "Changes to review"
            stage: "P5"
            Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                   text: "Zero works in its own git worktree; you read the diff and approve it before anything reaches your branch." }
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 80
                radius: theme.radiusSmall
                color: theme.bgSubcard
                border.width: 1
                border.color: theme.borderSubtle
                Text { anchors.centerIn: parent; text: "No changes to review"; color: theme.inkDim; font.pixelSize: theme.fontBody }
            }
        }
        Card {
            theme: root.theme
            Layout.fillWidth: true
            Layout.fillHeight: true
            icon: "terminal"
            title: "Checks"
            stage: "P5"
            Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.inkSecondary; font.pixelSize: theme.fontBody
                   text: "Builds and tests run sandboxed in the task's worktree, offline unless you allow the network." }
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 80
                radius: theme.radiusSmall
                color: theme.bgSubcard
                border.width: 1
                border.color: theme.borderSubtle
                Text { anchors.centerIn: parent; text: "No checks run"; color: theme.inkDim; font.pixelSize: theme.fontBody }
            }
        }
    }
}

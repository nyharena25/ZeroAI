import QtQuick
import QtQuick.Layouts

/**
 * A label and its value on one row. `tone` colours the value ("good", "warn", "bad",
 * "muted" or "" for plain); `stage` replaces the value with a Coming soon badge.
 */
RowLayout {
    id: row

    /** Shared Theme palette object. */
    required property var theme
    /** Label at the left. */
    property string label
    /** Value at the right. */
    property string value: ""
    /** "good", "warn", "bad", "muted" or "". */
    property string tone: ""
    /** Phase of a value not available yet; shows a badge instead of the value. */
    property string stage: ""
    /** True for a monospace value. */
    property bool mono: false

    Layout.fillWidth: true
    spacing: 8
    Text { text: row.label; color: theme.inkSecondary; font.pixelSize: theme.fontBody; Layout.fillWidth: true; elide: Text.ElideRight }
    Text {
        visible: row.stage === ""
        text: row.value
        color: row.tone === "good" ? theme.emerald : row.tone === "warn" ? theme.amber
             : row.tone === "bad" ? theme.rose : row.tone === "muted" ? theme.inkMuted : theme.inkPrimary
        font.pixelSize: theme.fontBody
        font.weight: row.tone === "good" || row.tone === "bad" || row.tone === "warn" ? Font.DemiBold : Font.Normal
        font.family: row.mono ? theme.fontMono : Qt.application.font.family
    }
    StageBadge { theme: row.theme; stage: row.stage; visible: row.stage !== "" }
}

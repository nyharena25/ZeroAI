import QtQuick
import QtQuick.Layouts

/**
 * Small upper-case label that opens a group of rows.
 */
Text {
    /** Shared Theme palette object. */
    required property var theme

    Layout.fillWidth: true
    color: theme.inkDim
    font.pixelSize: theme.fontLabel
    font.weight: Font.Bold
    font.letterSpacing: 1.1
    font.capitalization: Font.AllUppercase
}

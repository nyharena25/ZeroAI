import QtQuick
import QtQuick.Shapes

/**
 * Crisp geometric vector icon component rendered via QtQuick.Shapes (24x24 viewBox).
 * Replaces all emojis and raw Unicode glyphs across zeroai-app.
 */
Item {
    id: root

    /** Icon identifier key (e.g. "chat", "code", "mic", "settings", "zero-mark"). */
    property string name: ""
    /** Rendered square pixel size. */
    property int size: 16
    /** Stroke color for outline icons. */
    property color color: "#bcc2d2"
    /** Stroke width in 24px viewBox units. */
    property real strokeWidth: 1.75

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    /** Returns the SVG path data for a given icon name in a 24x24 coordinate space. */
    function pathFor(iconName) {
        switch (iconName) {
        case "panel-left":
            return "M 5 3 H 19 A 2 2 0 0 1 21 5 V 19 A 2 2 0 0 1 19 21 H 5 A 2 2 0 0 1 3 19 V 5 A 2 2 0 0 1 5 3 Z M 9 3 V 21";
        case "panel-right":
            return "M 5 3 H 19 A 2 2 0 0 1 21 5 V 19 A 2 2 0 0 1 19 21 H 5 A 2 2 0 0 1 3 19 V 5 A 2 2 0 0 1 5 3 Z M 15 3 V 21";
        case "settings":
            return "M 12 9 A 3 3 0 1 0 12 15 A 3 3 0 1 0 12 9 Z M 19.4 15 a 1.65 1.65 0 0 0 0.33 1.82 l 0.06 0.06 a 2 2 0 1 1 -2.83 2.83 l -0.06 -0.06 a 1.65 1.65 0 0 0 -1.82 -0.33 a 1.65 1.65 0 0 0 -1 1.51 V 21 a 2 2 0 1 1 -4 0 v -0.09 a 1.65 1.65 0 0 0 -1 -1.51 a 1.65 1.65 0 0 0 -1.82 0.33 l -0.06 0.06 a 2 2 0 1 1 -2.83 -2.83 l 0.06 -0.06 a 1.65 1.65 0 0 0 0.33 -1.82 a 1.65 1.65 0 0 0 -1.51 -1 H 3 a 2 2 0 1 1 0 -4 h 0.09 a 1.65 1.65 0 0 0 1.51 -1 a 1.65 1.65 0 0 0 -0.33 -1.82 l -0.06 -0.06 a 2 2 0 1 1 2.83 -2.83 l 0.06 0.06 a 1.65 1.65 0 0 0 1.82 0.33 H 9 a 1.65 1.65 0 0 0 1 -1.51 V 3 a 2 2 0 1 1 4 0 v 0.09 a 1.65 1.65 0 0 0 1 1.51 a 1.65 1.65 0 0 0 1.82 -0.33 l 0.06 -0.06 a 2 2 0 1 1 2.83 2.83 l -0.06 0.06 a 1.65 1.65 0 0 0 -0.33 1.82 v 0.08 a 1.65 1.65 0 0 0 1.51 1 H 21 a 2 2 0 1 1 0 4 h -0.09 a 1.65 1.65 0 0 0 -1.51 1 Z";
        case "search":
            return "M 11 4 A 7 7 0 1 0 11 18 A 7 7 0 1 0 11 4 Z M 21 21 L 16.65 16.65";
        case "plus":
            return "M 12 5 V 19 M 5 12 H 19";
        case "x":
            return "M 18 6 L 6 18 M 6 6 L 18 18";
        case "arrow-left":
            return "M 19 12 H 5 M 12 19 L 5 12 L 12 5";
        case "chevron-right":
            return "M 9 18 L 15 12 L 9 6";
        case "refresh":
            return "M 21 12 a 9 9 0 1 1 -2.64 -6.36 M 21 3 v 6 h -6";
        case "external-link":
            return "M 15 3 H 21 V 9 M 10 14 L 21 3 M 18 13 V 19 A 2 2 0 0 1 16 21 H 5 A 2 2 0 0 1 3 19 V 8 A 2 2 0 0 1 5 6 H 11";
        case "sun":
            return "M 12 8 A 4 4 0 1 0 12 16 A 4 4 0 1 0 12 8 Z M 12 2 V 4 M 12 20 V 22 M 4.93 4.93 L 6.34 6.34 M 17.66 17.66 L 19.07 19.07 M 2 12 H 4 M 20 12 H 22 M 6.34 17.66 L 4.93 19.07 M 19.07 4.93 L 17.66 6.34";
        case "moon":
            return "M 21 12.79 A 9 9 0 1 1 11.21 3 A 7 7 0 0 0 21 12.79 Z";
        case "palette":
            return "M 12 22 C 6.5 22 2 17.5 2 12 C 2 6.5 6.5 2 12 2 C 17.5 2 22 6 22 10.5 C 22 13 20 14.5 18 14.5 H 15.5 A 1.5 1.5 0 0 0 14 16 C 14 16.5 14.3 17 14.6 17.5 C 14.9 18 15 18.6 14.8 19.3 C 14.4 20.9 13.3 22 12 22 Z M 7.5 11.5 A 1 1 0 1 0 7.5 11.6 M 10.5 7.5 A 1 1 0 1 0 10.5 7.6 M 15.5 8.5 A 1 1 0 1 0 15.5 8.6";
        case "sliders":
            return "M 4 21 V 14 M 4 10 V 3 M 12 21 V 12 M 12 8 V 3 M 20 21 V 16 M 20 12 V 3 M 1 14 H 7 M 9 8 H 15 M 17 16 H 23";
        case "chat":
            return "M 21 15 a 2 2 0 0 1 -2 2 H 7 l -4 4 V 5 a 2 2 0 0 1 2 -2 h 14 a 2 2 0 0 1 2 2 Z";
        case "code":
            return "M 8 6 L 2 12 L 8 18 M 16 6 L 22 12 L 16 18 M 13.5 4 L 10.5 20";
        case "layers":
            return "M 12 2 L 2 7 L 12 12 L 22 7 L 12 2 Z M 2 17 L 12 22 L 22 17 M 2 12 L 12 17 L 22 12";
        case "globe":
            return "M 12 2 A 10 10 0 1 0 12 22 A 10 10 0 1 0 12 2 Z M 2 12 H 22 M 12 2 a 15.3 15.3 0 0 1 4 10 a 15.3 15.3 0 0 1 -4 10 a 15.3 15.3 0 0 1 -4 -10 a 15.3 15.3 0 0 1 4 -10 Z";
        case "mic":
            return "M 12 2 A 3 3 0 0 1 15 5 V 10 A 3 3 0 0 1 9 10 V 5 A 3 3 0 0 1 12 2 Z M 19 10 v 2 a 7 7 0 0 1 -14 0 v -2 M 12 19 V 22 M 8 22 H 16";
        case "folder":
            return "M 3 6.5 A 2.5 2.5 0 0 1 5.5 4 H 9 l 2 2 h 7.5 A 2.5 2.5 0 0 1 21 8.5 v 9 A 2.5 2.5 0 0 1 18.5 20 h -13 A 2.5 2.5 0 0 1 3 17.5 Z";
        case "wrench":
            return "M 14.7 6.3 a 1 1 0 0 0 0 1.4 l 1.6 1.6 a 1 1 0 0 0 1.4 0 l 3.77 -3.77 a 6 6 0 0 1 -7.94 7.94 l -6.91 6.91 a 2.12 2.12 0 0 1 -3 -3 l 6.91 -6.91 a 6 6 0 0 1 7.94 -7.94 l -3.76 3.76 Z";
        case "database":
            return "M 12 2 C 7.03 2 3 3.34 3 5 C 3 6.66 7.03 8 12 8 C 16.97 8 21 6.66 21 5 C 21 3.34 16.97 2 12 2 Z M 21 12 c 0 1.66 -4 3 -9 3 s -9 -1.34 -9 -3 M 3 5 v 14 c 0 1.66 4 3 9 3 s 9 -1.34 9 -3 V 5";
        case "lock":
            return "M 6 11 H 18 A 2 2 0 0 1 20 13 V 19 A 2 2 0 0 1 18 21 H 6 A 2 2 0 0 1 4 19 V 13 A 2 2 0 0 1 6 11 Z M 8 11 V 7 a 4 4 0 0 1 8 0 v 4";
        case "unlock":
            return "M 6 11 H 18 A 2 2 0 0 1 20 13 V 19 A 2 2 0 0 1 18 21 H 6 A 2 2 0 0 1 4 19 V 13 A 2 2 0 0 1 6 11 Z M 8 11 V 7 a 4 4 0 0 1 7.5 -2";
        case "shield":
            return "M 12 22 s 8 -4 8 -10 V 5 l -8 -3 l -8 3 v 7 c 0 6 8 10 8 10 Z";
        case "shield-alert":
            return "M 12 22 s 8 -4 8 -10 V 5 l -8 -3 l -8 3 v 7 c 0 6 8 10 8 10 Z M 12 8 V 12 M 12 16 H 12.02";
        case "stop":
            return "M 7.86 2 H 16.14 L 22 7.86 V 16.14 L 16.14 22 H 7.86 L 2 16.14 V 7.86 Z M 9 9 H 15 V 15 H 9 Z";
        case "bot":
            return "M 12 8 V 4 H 8 M 6 8 H 18 A 2 2 0 0 1 20 10 V 18 A 2 2 0 0 1 18 20 H 6 A 2 2 0 0 1 4 18 V 10 A 2 2 0 0 1 6 8 Z M 2 14 H 4 M 20 14 H 22 M 9 13 V 15 M 15 13 V 15";
        case "spark":
            return "M 12 2 L 14.6 9.4 L 22 12 L 14.6 14.6 L 12 22 L 9.4 14.6 L 2 12 L 9.4 9.4 Z";
        case "user":
            return "M 20 21 v -2 a 4 4 0 0 0 -4 -4 H 8 a 4 4 0 0 0 -4 4 v 2 M 12 3 A 4 4 0 1 0 12 11 A 4 4 0 1 0 12 3 Z";
        case "zero-mark":
            return "M 5 19 L 12 4 L 19 19 M 8.5 14 H 15.5 M 4 6 H 12 L 5 18";
        case "paperclip":
            return "M 21.44 11.05 l -9.19 9.19 a 6 6 0 0 1 -8.49 -8.49 l 9.19 -9.19 a 4 4 0 0 1 5.66 5.66 l -9.2 9.19 a 2 2 0 0 1 -2.83 -2.83 l 8.49 -8.48";
        case "send":
            return "M 12 19 V 5 M 5 12 L 12 5 L 19 12";
        case "list-plus":
            return "M 11 12 H 3 M 16 6 H 3 M 16 18 H 3 M 18 9 V 15 M 21 12 H 15";
        case "pause":
            return "M 6 4 H 10 V 20 H 6 Z M 14 4 H 18 V 20 H 14 Z";
        case "play":
            return "M 6 4 L 20 12 L 6 20 Z";
        case "undo":
            return "M 3 7 v 6 h 6 M 21 17 a 9 9 0 0 0 -9 -9 a 9 9 0 0 0 -6 2.3 L 3 13";
        case "image":
            return "M 5 3 H 19 A 2 2 0 0 1 21 5 V 19 A 2 2 0 0 1 19 21 H 5 A 2 2 0 0 1 3 19 V 5 A 2 2 0 0 1 5 3 Z M 8.5 7.5 A 1 1 0 1 0 8.5 9.5 A 1 1 0 1 0 8.5 7.5 Z M 21 15 L 16 10 L 5 21";
        case "film":
            return "M 4.5 4 H 19.5 A 2.5 2.5 0 0 1 22 6.5 V 17.5 A 2.5 2.5 0 0 1 19.5 20 H 4.5 A 2.5 2.5 0 0 1 2 17.5 V 6.5 A 2.5 2.5 0 0 1 4.5 4 Z M 7 4 V 20 M 17 4 V 20 M 2 9.5 H 7 M 17 9.5 H 22 M 2 14.5 H 7 M 17 14.5 H 22";
        case "volume":
            return "M 11 5 L 6 9 H 2 V 15 H 6 L 11 19 Z M 15.54 8.46 a 5 5 0 0 1 0 7.07 M 19.07 4.93 a 10 10 0 0 1 0 14.14";
        case "grid":
            return "M 5 3 H 8.5 A 2 2 0 0 1 10.5 5 V 8.5 A 2 2 0 0 1 8.5 10.5 H 5 A 2 2 0 0 1 3 8.5 V 5 A 2 2 0 0 1 5 3 Z M 15.5 3 H 19 A 2 2 0 0 1 21 5 V 8.5 A 2 2 0 0 1 19 10.5 H 15.5 A 2 2 0 0 1 13.5 8.5 V 5 A 2 2 0 0 1 15.5 3 Z M 5 13.5 H 8.5 A 2 2 0 0 1 10.5 15.5 V 19 A 2 2 0 0 1 8.5 21 H 5 A 2 2 0 0 1 3 19 V 15.5 A 2 2 0 0 1 5 13.5 Z M 15.5 13.5 H 19 A 2 2 0 0 1 21 15.5 V 19 A 2 2 0 0 1 19 21 H 15.5 A 2 2 0 0 1 13.5 19 V 15.5 A 2 2 0 0 1 15.5 13.5 Z";
        case "terminal":
            return "M 5.5 4 H 18.5 A 2.5 2.5 0 0 1 21 6.5 V 17.5 A 2.5 2.5 0 0 1 18.5 20 H 5.5 A 2.5 2.5 0 0 1 3 17.5 V 6.5 A 2.5 2.5 0 0 1 5.5 4 Z M 7 9 L 11 12 L 7 15 M 13 15 H 17";
        case "git-branch":
            return "M 6 3 V 15 M 18 3 A 3 3 0 1 0 18 9 A 3 3 0 1 0 18 3 Z M 6 15 A 3 3 0 1 0 6 21 A 3 3 0 1 0 6 15 Z M 18 9 a 9 9 0 0 1 -9 9";
        case "monitor":
            return "M 4 3 H 20 A 2 2 0 0 1 22 5 V 15 A 2 2 0 0 1 20 17 H 4 A 2 2 0 0 1 2 15 V 5 A 2 2 0 0 1 4 3 Z M 8 21 H 16 M 12 17 V 21";
        case "cloud":
            return "M 18 10 h -1.26 A 8 8 0 1 0 9 20 h 9 a 5 5 0 0 0 0 -10 Z";
        case "cpu":
            return "M 6 4 H 18 A 2 2 0 0 1 20 6 V 18 A 2 2 0 0 1 18 20 H 6 A 2 2 0 0 1 4 18 V 6 A 2 2 0 0 1 6 4 Z M 10 9 H 14 A 1 1 0 0 1 15 10 V 14 A 1 1 0 0 1 14 15 H 10 A 1 1 0 0 1 9 14 V 10 A 1 1 0 0 1 10 9 Z M 9 1 V 4 M 15 1 V 4 M 9 20 V 23 M 15 20 V 23 M 20 9 H 23 M 20 14 H 23 M 1 9 H 4 M 1 14 H 4";
        case "file":
            return "M 14 2 H 6 a 2 2 0 0 0 -2 2 v 16 a 2 2 0 0 0 2 2 h 12 a 2 2 0 0 0 2 -2 V 8 Z M 14 2 V 8 H 20";
        case "check":
            return "M 20 6 L 9 17 L 4 12";
        case "alert-triangle":
            return "M 10.29 3.86 L 1.82 18 a 2 2 0 0 0 1.71 3 h 16.94 a 2 2 0 0 0 1.71 -3 L 13.71 3.86 a 2 2 0 0 0 -3.42 0 Z M 12 9 V 13 M 12 17 H 12.02";
        default:
            return "M 12 4 A 8 8 0 1 0 12 20 A 8 8 0 1 0 12 4 Z";
        }
    }

    Shape {
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        transform: Scale {
            xScale: root.size / 24.0
            yScale: root.size / 24.0
        }

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.color
            strokeWidth: root.strokeWidth
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.pathFor(root.name)
            }
        }
    }
}

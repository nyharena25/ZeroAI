import QtQuick

/**
 * Theme palette provider for the four ZeroOS desktop themes
 * (carbon, light, nord, violet), matching ZEROOS-DESKTOP-DESIGN.md section 2.
 */
QtObject {
    id: root

    /** Active palette ("carbon", "light", "nord", "violet"); follows the desktop unless chosen in Settings. */
    property string themeId: "carbon"

    /** True when the light Alabaster palette is active. */
    readonly property bool isLight: themeId === "light"

    /** Deepest background colour. */
    readonly property color bgVoid: themeId === "light" ? "#eceef3"
        : themeId === "nord" ? "#0c121b"
        : themeId === "violet" ? "#0c0b14" : "#0a0b0f"

    /** Main window surface colour. */
    readonly property color bgSurface: themeId === "light" ? "#ffffff"
        : themeId === "nord" ? "#141e2c"
        : themeId === "violet" ? "#181628" : "#13161e"

    /** Left sidebar background colour. */
    readonly property color bgTree: themeId === "light" ? "#f2f4f8"
        : themeId === "nord" ? "#101824"
        : themeId === "violet" ? "#100f1c" : "#101219"

    /** Card / elevated sub-panel colour. */
    readonly property color bgSubcard: themeId === "light" ? "#f4f5f9"
        : themeId === "nord" ? "#192436"
        : themeId === "violet" ? "#131222" : "#191c26"

    /** Elevated card surface for composer and active inspectors. */
    readonly property color bgElevated: themeId === "light" ? "#ffffff"
        : themeId === "nord" ? "#1c293d"
        : themeId === "violet" ? "#1c1a2e" : "#1d212d"

    /** Hover / ghost button fill. */
    readonly property color bgGhost: themeId === "light" ? "#120f172a"
        : themeId === "nord" ? "#14badaff" : "#12ffffff"

    /** Code block background. */
    readonly property color bgCode: themeId === "light" ? "#f5f6fa"
        : themeId === "nord" ? "#0d141f"
        : themeId === "violet" ? "#0b0a14" : "#0d0f14"

    /** Code block foreground ink. */
    readonly property color inkCode: themeId === "light" ? "#1f2937"
        : themeId === "nord" ? "#d8e6f5" : "#dce1ee"

    /** Primary ink colour. */
    readonly property color inkPrimary: themeId === "light" ? "#111827"
        : themeId === "nord" ? "#eef4fb" : "#f1f3f8"

    /** Secondary ink colour. */
    readonly property color inkSecondary: themeId === "light" ? "#374151"
        : themeId === "nord" ? "#b6c5d9" : "#bcc2d2"

    /** Muted label ink colour. */
    readonly property color inkMuted: themeId === "light" ? "#5b6476"
        : themeId === "nord" ? "#8496af" : "#8a91a4"

    /** Dim group header ink colour. */
    readonly property color inkDim: themeId === "light" ? "#7b8496"
        : themeId === "nord" ? "#5e7089" : "#646b7e"

    /** Primary accent colour (Violet or Arctic Cyan). */
    readonly property color accent: themeId === "light" ? "#7c3aed"
        : themeId === "nord" ? "#38bdf8" : "#8b5cf6"

    /** Subtle accent tint for active pills. */
    readonly property color accentSoft: themeId === "light" ? "#1a7c3aed"
        : themeId === "nord" ? "#2438bdf8" : "#228b5cf6"

    /** Accent label ink. */
    readonly property color accentInk: themeId === "light" ? "#6d28d9"
        : themeId === "nord" ? "#7dd3fc" : "#c4b5fd"

    /** Cyan status accent. */
    readonly property color cyan: themeId === "light" ? "#0891b2" : "#22d3ee"

    /** Cyan soft background. */
    readonly property color cyanSoft: themeId === "light" ? "#1a0891b2" : "#2222d3ee"

    /** Emerald safe/local accent. */
    readonly property color emerald: themeId === "light" ? "#059669" : "#34d399"

    /** Emerald soft background. */
    readonly property color emeraldSoft: themeId === "light" ? "#1a059669" : "#2234d399"

    /** Amber warning/untrusted accent. */
    readonly property color amber: themeId === "light" ? "#d97706" : "#fbbf24"

    /** Amber soft background. */
    readonly property color amberSoft: themeId === "light" ? "#1cd97706" : "#22fbbf24"

    /** Rose danger/emergency-stop accent. */
    readonly property color rose: themeId === "light" ? "#dc2626" : "#f87171"

    /** Rose soft background. */
    readonly property color roseSoft: themeId === "light" ? "#1adc2626" : "#22f87171"

    /** Hairline border colour. */
    readonly property color borderSubtle: themeId === "light" ? "#1a0f172a"
        : themeId === "nord" ? "#1c94c5ff"
        : themeId === "violet" ? "#26a78bfa" : "#16ffffff"

    /** Medium contrast border colour for interactive panels. */
    readonly property color borderMedium: themeId === "light" ? "#290f172a"
        : themeId === "nord" ? "#3394c5ff"
        : themeId === "violet" ? "#40a78bfa" : "#26ffffff"

    /** Active border colour. */
    readonly property color borderActive: themeId === "light" ? "#8a7c3aed"
        : themeId === "nord" ? "#8f38bdf8" : "#948b5cf6"

    /** Gap between every block of the window, as between tiled windows on the desktop (OS-214). */
    readonly property int gap: 6
    /** Inner padding of a card. */
    readonly property int pad: 12
    /** Corner radius of cards. */
    readonly property int radius: 12
    /** Corner radius of buttons and small controls. */
    readonly property int radiusSmall: 8
    /** Height of buttons, fields and tabs. */
    readonly property int control: 32
    /** Font size of card titles. */
    readonly property int fontTitle: 14
    /** Font size of body text. */
    readonly property int fontBody: 13
    /** Font size of secondary text. */
    readonly property int fontSmall: 11
    /** Font size of section labels. */
    readonly property int fontLabel: 10

    /** Monospace font family. */
    readonly property string fontMono: "JetBrains Mono, Fira Code, monospace"
}

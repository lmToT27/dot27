pragma Singleton
import QtQuick
import "../services"

QtObject {
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 14

    readonly property int barHeight: 35

    readonly property int controlCenterWidth: 380
    readonly property int controlCenterCornerRadius: FocusModeState.enabled ? 12 : 24

    readonly property int radiusOuter: FocusModeState.enabled ? 10 : 16
    readonly property int radiusInner: FocusModeState.enabled ? 6 : 10

    readonly property int paddingH: 12
    readonly property int paddingV: 4
    readonly property int moduleGap: 8

    readonly property color surface: Theme.bg
    readonly property color tooltipBg: Theme.bg

    readonly property color warning: "#e0af68"
    readonly property color critical: "#f7768e"
    readonly property color charging: "#9ece6a"

    readonly property int animFast: FocusModeState.enabled ? 90 : 150
    readonly property int animMedium: FocusModeState.enabled ? 140 : 300
    readonly property int popDuration: FocusModeState.enabled ? 120 : 300
    readonly property int pillResizeDuration: FocusModeState.enabled ? 140 : 400
    readonly property int popEasing: FocusModeState.enabled ? Easing.OutCubic : Easing.OutBack
}

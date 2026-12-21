import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../config"
import "../services"

PanelWindow {
    id: root

    readonly property int pillWidth: 420
    readonly property int pillHeight: 100
    readonly property int contentMargin: 16
    readonly property int swatchSize: 60
    readonly property int pillRadius: 32

    readonly property bool pickerOpen: ThemePickerState.open

    implicitWidth: pillWidth
    implicitHeight: pillHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:theme-picker"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    visible: false

    onPickerOpenChanged: {
        if (root.pickerOpen) {
            root.visible = true
            colorInput.text = "#"
            Qt.callLater(() => colorInput.forceActiveFocus())
        } else {
            hideTimer.restart()
        }
    }

    Timer {
        id: hideTimer
        interval: Appearance.animFast + 50
        onTriggered: if (!root.pickerOpen) root.visible = false
    }

    Shortcut {
        sequence: "Escape"
        onActivated: ThemePickerState.hide()
    }

    function isValidHex(hex) {
        return /^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$/.test(hex)
    }

    function applyTheme(hexCode) {
        if (!root.isValidHex(hexCode)) return
        // Same PATH gap as WallpaperPickerWindow.executeCurrentWallpaper —
        // quickshell's PATH doesn't include ~/.local/bin.
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/changetheme.sh", hexCode])
        ThemePickerState.hide()
    }

    Rectangle {
        anchors.fill: parent
        color: Appearance.tooltipBg
        radius: root.pillRadius
        border.width: 0
        border.color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.1)

        opacity: root.pickerOpen ? 1 : 0
        scale: root.pickerOpen ? 1 : 0.9
        Behavior on opacity { NumberAnimation { duration: Appearance.animFast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Appearance.animFast; easing.type: Appearance.popEasing } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: root.contentMargin
            spacing: root.contentMargin

            Rectangle {
                Layout.preferredWidth: root.swatchSize
                Layout.preferredHeight: root.swatchSize
                radius: Appearance.radiusOuter
                color: root.isValidHex(colorInput.text) ? colorInput.text : "transparent"
                border.width: 1
                border.color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.2)
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Appearance.radiusOuter
                color: Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, 0.4)

                TextInput {
                    id: colorInput
                    anchors.fill: parent
                    anchors.leftMargin: root.contentMargin
                    anchors.rightMargin: root.contentMargin
                    verticalAlignment: Text.AlignVCenter
                    font.family: Appearance.fontFamily
                    font.pixelSize: 18
                    color: Theme.fg
                    text: "#"
                    clip: true
                    selectByMouse: true

                    Keys.onReturnPressed: root.applyTheme(text)
                    Keys.onEnterPressed: root.applyTheme(text)
                }
            }

            Rectangle {
                Layout.preferredWidth: root.swatchSize
                Layout.preferredHeight: root.swatchSize
                radius: Appearance.radiusOuter
                color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.1)

                Text {
                    anchors.centerIn: parent
                    text: "󰈋"
                    font.family: Appearance.fontFamily
                    font.pixelSize: 22
                    color: Theme.fg
                }

                MouseArea {
                    id: eyedropperMouseArea
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true

                    Rectangle {
                        anchors.fill: parent
                        radius: Appearance.radiusOuter
                        color: Theme.fg
                        opacity: eyedropperMouseArea.containsMouse ? 0.15 : 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }

                    onClicked: {
                        ThemePickerState.hide()
                        Quickshell.execDetached(["sh", "-c", "color=$(hyprpicker --format=hex) && [ -n \"$color\" ] && \"$HOME/.local/bin/changetheme.sh\" \"$color\""])
                    }
                }
            }
        }
    }
}

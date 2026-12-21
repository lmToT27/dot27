pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property bool requestedOpen: true
    readonly property bool open: requestedOpen && !FocusModeState.enabled

    function toggle() { if (!FocusModeState.enabled) root.requestedOpen = !root.requestedOpen }
    function show() { if (!FocusModeState.enabled) root.requestedOpen = true }
    function hide() { if (!FocusModeState.enabled) root.requestedOpen = false }

    readonly property IpcHandler ipc: IpcHandler {
        target: "topbar"
        function toggle(): void { root.toggle() }
        function show(): void { root.show() }
        function hide(): void { root.hide() }
    }
}

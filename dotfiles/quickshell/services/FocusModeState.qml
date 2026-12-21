pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property bool enabled: false
    property bool refreshPending: false

    function refreshTheme() {
        if (writer.running) {
            root.refreshPending = true
            return
        }
        root.refreshPending = false
        writer.command = [Quickshell.env("HOME") + "/.local/bin/focus-mode.sh", "--refresh"]
        writer.running = true
    }

    readonly property Connections themeChanges: Connections {
        target: Theme
        function onAccentHexChanged() { root.refreshTheme() }
    }

    function toggle() {
        if (!writer.running) {
            writer.command = [Quickshell.env("HOME") + "/.local/bin/focus-mode.sh"]
            writer.running = true
        }
    }

    readonly property FileView stateFile: FileView {
        path: Quickshell.env("HOME") + "/.local/state/dot27/focus-mode.kdl"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.enabled = text().startsWith("// dot27-focus-enabled\n")
        onLoadFailed: root.enabled = false
    }

    readonly property Process writer: Process {
        command: [Quickshell.env("HOME") + "/.local/bin/focus-mode.sh", "--init"]
        running: true
        onExited: exitCode => {
            root.stateFile.reload()
            if (exitCode !== 0)
                console.warn("Focus mode: could not update niri configuration")
            if (root.refreshPending)
                Qt.callLater(root.refreshTheme)
        }
    }

    readonly property IpcHandler ipc: IpcHandler {
        target: "focusmode"
        function toggle(): void { root.toggle() }
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../structure"
import "../themes"

Singleton {
    id: root

    // Brightness percentage (1-100).
    property int percentage: 0

    // Brightness icon.
    property string icon: Icons.brightness

    // Becomes true after the first successful read from brightnessctl.
    // Stays false on machines with no backlight, so the widget can hide itself.
    property bool available: false

    // Step used by increase() / decrease(), in percentage points.
    property int step: 5

    // Geometry of the slider popup. shell.qml binds these so the panel sits
    // directly underneath the brightness pill.
    property int menuTopMargin: 35
    property int menuLeftMargin: 5
    property int menuWidth: 50

    // Latest value requested while a brightnessctl write is in flight.
    property int pendingBrightness: -1

    function openMenu() { Popups.open("brightness") }
    function closeMenu() { Popups.close("brightness") }
    function toggleMenu() { Popups.toggle("brightness") }

    // Read brightness. `brightnessctl -m` prints: device,class,current,percent%,max
    Process {
        id: reader

        command: ["brightnessctl", "-m"]

        stdout: SplitParser {
            onRead: data => {
                const parts = data.trim().split(",")

                if (parts.length >= 4) {
                    const value = parseInt(parts[3].replace("%", ""), 10)

                    if (!isNaN(value)) {
                        root.percentage = value
                        root.available = true
                    }
                }
            }
        }
    }

    // Write brightness.
    Process {
        id: writer

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("Brightness: failed to set brightness, exit code", exitCode)
                root.pendingBrightness = -1
                return
            }

            // A slider drag may have queued a newer value while this write was
            // running. Apply the newest one instead of dropping it.
            if (root.pendingBrightness >= 0) {
                const next = root.pendingBrightness
                root.pendingBrightness = -1
                root.applyBrightness(next)
                return
            }

            reader.running = true
        }
    }

    function applyBrightness(level) {
        writer.command = ["brightnessctl", "set", level + "%"]
        writer.running = true
    }

    // Set brightness to an absolute percentage (clamped to 1-100 so the
    // screen can never be turned fully black).
    function setBrightness(value) {
        const level = Math.max(1, Math.min(100, Math.round(value)))

        // Keep the slider responsive even when a write is already running.
        root.percentage = level

        if (writer.running) {
            root.pendingBrightness = level
            return
        }

        applyBrightness(level)
    }

    function increase() {
        setBrightness(percentage + step)
    }

    function decrease() {
        setBrightness(percentage - step)
    }

    // Floating vertical brightness slider, aligned under the brightness pill.
    SliderPopup {
        id: menu

        visible: Popups.current === "brightness"
        extraWindow: Popups.barWindow
        accentColor: Gruvboxd.orangeBright
        value: root.percentage
        from: 1
        to: 100

        panelWidth: root.menuWidth
        menuTopMargin: root.menuTopMargin
        menuLeftMargin: root.menuLeftMargin

        onMoved: value => root.setBrightness(value)
        onDismissed: root.closeMenu()
    }

    IpcHandler {
        target: "brightness"

        function toggle(): void { root.toggleMenu() }
        function open(): void { root.openMenu() }
        function close(): void { root.closeMenu() }
    }

    // Initial read.
    Component.onCompleted: reader.running = true

    // Periodically pick up changes made outside the shell (keys, other tools).
    Timer {
        interval: 1000
        repeat: true
        running: true

        onTriggered: {
            if (!reader.running)
                reader.running = true
        }
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../structure"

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
            if (exitCode === 0)
                reader.running = true
            else
                console.warn("Brightness: failed to set brightness, exit code", exitCode)
        }
    }

    // Set brightness to an absolute percentage (clamped to 1-100 so the
    // screen can never be turned fully black).
    function setBrightness(value) {
        const level = Math.max(1, Math.min(100, Math.round(value)))

        if (writer.running)
            return

        writer.command = ["brightnessctl", "set", level + "%"]
        root.percentage = level
        writer.running = true
    }

    function increase() {
        setBrightness(percentage + (step/100))
    }

    function decrease() {
        setBrightness(percentage - (step/100))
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

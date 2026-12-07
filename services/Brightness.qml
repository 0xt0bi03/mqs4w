
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    // Brightness percentage
    property int percentage: 0

    // Brightness icon
    property string icon: "󰃠"

    // Read brightness
    Process {
        id: reader

        command: ["brightnessctl", "-m"]

        stdout: SplitParser {
            onRead: data => {
                const parts = data.trim().split(",")

                if (parts.length >= 4) {
                    const value = parseInt(
                        parts[3].replace("%", ""),
                        10
                    )

                    if (!isNaN(value)) {
                        root.percentage = value
                    }
                }
            }
        }
    }

    // Write brightness
    Process {
        id: writer

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                reader.running = true
            } else {
                console.warn("Failed to set brightness:", exitCode)
            }
        }
    }

    // Set brightness
    function setBrightness(value) {
        const level = Math.max(
            1,
            Math.min(100, Math.round(value))
        )

        if (writer.running)
            return

        writer.command = [
            "brightnessctl",
            "set",
            level + "%"
        ]

        writer.running = true
    }

    // Increase brightness
    function increase() {
        setBrightness(percentage + (5/100))
    }

    // Decrease brightness
    function decrease() {
        setBrightness(percentage - 5)
    }

    // Initial brightness read
    Component.onCompleted: {
        reader.running = true
    }

    // Periodically refresh brightness
    Timer {
        interval: 100
        repeat: true
        running: true

        onTriggered: {
            if (!reader.running)
                reader.running = true
        }
    }
}

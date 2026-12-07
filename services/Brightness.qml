
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Current brightness percentage.
    property int percentage: 0
    property string icon: "󰃠"

    // Read current brightness.
    Process {
        id: reader

        command: ["brightnessctl", "-m"]

        stdout: SplitParser {
            onRead: data => {
                const parts = data.trim().split(",")

                if (parts.length >= 4) {
                    root.percentage = parseInt(
                        parts[3].replace("%", "")
                    )
                }
            }
        }
    }

    // Set brightness.
    Process {
        id: writer
    }

    function setBrightness(value) {
        const level = Math.max(1, Math.min(100, Math.round(value)))

        writer.command = [
            "brightnessctl",
            "set",
            level + "%"
        ]

        writer.running = true
    }

    function increase() {
        setBrightness(percentage + 5)
    }

    function decrease() {
        setBrightness(percentage - 5)
    }

    Component.onCompleted: {
        reader.running = true
    }

    // Periodically refresh brightness.
    Timer {
        interval: 2000
        repeat: true
        running: true

        onTriggered: {
            reader.running = true
        }
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../structure"

// Reports RAM usage by parsing /proc/meminfo.
Singleton {
    id: root

    // Raw values in bytes.
    property real totalBytes: 0
    property real availableBytes: 0
    property real usedBytes: 0

    // True once /proc/meminfo has been read successfully.
    readonly property bool available: totalBytes > 0

    readonly property int percentage:
        totalBytes > 0 ? Math.round(usedBytes / totalBytes * 100) : 0

    // Human readable amounts, e.g. "6.04GiB".
    readonly property string used: formatBytes(usedBytes)
    readonly property string total: formatBytes(totalBytes)

    // Memory icon.
    readonly property string icon: Icons.memory

    function formatBytes(bytes) {
        const gib = bytes / (1024 * 1024 * 1024)
        return gib.toFixed(2) + "GiB"
    }

    Process {
        id: reader

        command: ["cat", "/proc/meminfo"]

        stdout: StdioCollector {
            onStreamFinished: {
                const text = this.text
                const total = text.match(/^MemTotal:\s+(\d+)\s+kB/m)
                const avail = text.match(/^MemAvailable:\s+(\d+)\s+kB/m)

                if (!total || !avail)
                    return

                const totalKb = parseInt(total[1], 10)
                const availKb = parseInt(avail[1], 10)

                if (isNaN(totalKb) || isNaN(availKb))
                    return

                root.totalBytes = totalKb * 1024
                root.availableBytes = availKb * 1024
                root.usedBytes = Math.max(0, root.totalBytes - root.availableBytes)
            }
        }
    }

    // Refresh once every two seconds.
    Timer {
        interval: 2000
        repeat: true
        running: true

        onTriggered: {
            if (!reader.running)
                reader.running = true
        }
    }

    Component.onCompleted: reader.running = true
}

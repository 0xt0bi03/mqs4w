pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../structure"

// Reports the current throughput of the first wireless interface, using
// /proc/net/wireless to find the interface and /proc/net/dev for the counters.
Singleton {
    id: root

    // Detected wireless interface, e.g. "wlo1".
    property string interfaceName: ""

    // True when a wireless interface exists, so the pill can hide itself.
    property bool available: false

    // Current combined receive + transmit throughput.
    property real bytesPerSecond: 0

    // Wifi icon.
    readonly property string icon: Icons.wifi

    // Human readable speed, e.g. "1.2 Mb/s".
    readonly property string speed: {
        const bits = bytesPerSecond * 8

        if (bits >= 1e9)
            return (bits / 1e9).toFixed(1) + " Gb/s"
        if (bits >= 1e6)
            return (bits / 1e6).toFixed(1) + " Mb/s"
        if (bits >= 1e3)
            return (bits / 1e3).toFixed(1) + " Kb/s"

        return bits.toFixed(1) + " b/s"
    }

    // Previous counters, used to calculate the rate between samples.
    property double lastRx: 0
    property double lastTx: 0
    property double lastSampleTime: 0

    // Find a wireless interface.
    Process {
        id: interfaceReader

        command: ["cat", "/proc/net/wireless"]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n")

                for (let i = 0; i < lines.length; i++) {
                    const match = lines[i].match(/^\s*([^:\s]+):/)

                    if (match) {
                        root.interfaceName = match[1]
                        root.available = true

                        if (!reader.running)
                            reader.running = true

                        return
                    }
                }

                root.available = false
            }
        }
    }

    // Read byte counters for the detected interface.
    Process {
        id: reader

        command: ["cat", "/proc/net/dev"]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i]
                    const colon = line.indexOf(":")

                    if (colon < 0)
                        continue

                    if (line.slice(0, colon).trim() !== root.interfaceName)
                        continue

                    const fields = line.slice(colon + 1).trim().split(/\s+/)

                    if (fields.length < 9)
                        return

                    const rx = parseInt(fields[0], 10)
                    const tx = parseInt(fields[8], 10)

                    if (isNaN(rx) || isNaN(tx))
                        return

                    const now = Date.now()

                    if (root.lastSampleTime > 0) {
                        const seconds = (now - root.lastSampleTime) / 1000
                        const delta = (rx - root.lastRx) + (tx - root.lastTx)

                        root.bytesPerSecond =
                            seconds > 0 && delta >= 0 ? delta / seconds : 0
                    }

                    root.lastRx = rx
                    root.lastTx = tx
                    root.lastSampleTime = now

                    return
                }

                // Interface vanished or the counters could not be read.
                root.bytesPerSecond = 0
            }
        }
    }

    // Sample once per second.
    Timer {
        interval: 1000
        repeat: true
        running: root.available

        onTriggered: {
            if (!reader.running)
                reader.running = true
        }
    }

    // Keep looking if there was no wireless interface at startup.
    Timer {
        interval: 5000
        repeat: true
        running: !root.available

        onTriggered: {
            if (!interfaceReader.running)
                interfaceReader.running = true
        }
    }

    Component.onCompleted: interfaceReader.running = true
}

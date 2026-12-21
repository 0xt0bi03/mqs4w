import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Battery notifications pushed through dunst.
//
//   - <= 30% while discharging: critical notification (battery saver)
//   - 100%: normal notification (fully charged)
//
// Each notification fires once per crossing; it re-arms after the battery
// moves away from the threshold so it does not spam on every percentage tick.
QtObject {
    id: root

    // Primary (composite) battery, same source the battery pill uses.
    readonly property var device: UPower.displayDevice
    readonly property bool available:
        device !== null && device.isLaptopBattery
    readonly property int percentage:
        available ? Math.round(device.percentage * 100) : 0
    readonly property bool charging:
        available && device.state === UPowerDeviceState.Charging

    // Guards so each threshold notifies only once per crossing.
    property bool lowNotified: false
    property bool fullNotified: false

    property Process notifyProcess: Process {
        id: notifyProcess

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("notifications: dunstify exited with code", exitCode)
        }
    }

    function push(urgency, icon, summary, body) {
        notifyProcess.command = [
            "dunstify",
            "-u", urgency,
            "-a", "Battery",
            "-i", icon,
            summary, body
        ]
        notifyProcess.running = true
    }

    function checkBattery() {
        if (!available)
            return

        // 30% battery saver warning (critical).
        if (percentage <= 30 && !charging) {
            if (!lowNotified) {
                lowNotified = true
                push("critical", "battery-caution",
                    "Battery low (" + percentage + "%)",
                    "Battery is at " + percentage
                    + "%. Enable battery saver or plug in a charger.")
            }
        } else if (percentage > 30 || charging) {
            lowNotified = false
        }

        // 100% fully charged (normal).
        if (percentage >= 100) {
            if (!fullNotified) {
                fullNotified = true
                push("normal", "battery-full",
                    "Battery fully charged",
                    "Battery is at 100% and ready to unplug.")
            }
        } else if (percentage <= 95) {
            fullNotified = false
        }
    }

    onAvailableChanged: checkBattery()
    onPercentageChanged: checkBattery()
    onChargingChanged: checkBattery()

    Component.onCompleted: checkBattery()
}

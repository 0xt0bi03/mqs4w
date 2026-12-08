pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import "../structure"

Singleton {
    id: root

    // The system's primary (composite) battery device.
    readonly property var device: UPower.displayDevice

    // True when a laptop battery exists. Use this to hide the widget on desktops.
    readonly property bool available:
        device !== null && device.isLaptopBattery

    // UPower reports percentage as a fraction (0.0 to 1.0).
    readonly property int percentage:
        available ? Math.round(device.percentage * 100) : 0

    // Whether the battery is currently charging.
    readonly property bool charging:
        available && device.state === UPowerDeviceState.Charging

    // Pick an icon based on charge level and charging state.
    readonly property string icon: {
        if (charging)
            return Icons.batteryCharging

        if (percentage <= 10)
            return Icons.batteryOutline
        else if (percentage <= 20)
            return Icons.battery10
        else if (percentage <= 30)
            return Icons.battery20
        else if (percentage <= 40)
            return Icons.battery30
        else if (percentage <= 50)
            return Icons.battery40
        else if (percentage <= 60)
            return Icons.battery50
        else if (percentage <= 70)
            return Icons.battery60
        else if (percentage <= 80)
            return Icons.battery70
        else if (percentage <= 90)
            return Icons.battery80
        else if (percentage == 100)
            return Icons.batteryFull
        else
            return Icons.battery90
    }
}

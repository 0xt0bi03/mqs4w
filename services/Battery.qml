pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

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
            return "󰂄"

        if (percentage <= 10)
            return "󰂎"
        else if (percentage <= 20)
            return "󰁺"
        else if (percentage <= 30)
            return "󰁻"
        else if (percentage <= 40)
            return "󰁼"
        else if (percentage <= 50)
            return "󰁽"
        else if (percentage <= 60)
            return "󰁾"
        else if (percentage <= 70)
            return "󰁿"
        else if (percentage <= 80)
            return "󰂀"
        else if (percentage <= 90)
            return "󰂁"
        else if (percentage == 100)
            return "󰁹"
        else
            return "󰂂"
    }
}


import QtQuick
import Quickshell
import Quickshell.Services.UPower

QtObject {
    id: root

    // Get the system's primary battery device.
    readonly property var device: UPower.displayDevice

    // Check whether a laptop battery is available.
    readonly property bool available: device.isLaptopBattery

    // Get the battery percentage.
    // UPower provides this value as a fraction (0.0 to 1.0).
    readonly property int percentage: Math.round(device.percentage * 100)

    // Check whether the battery is charging.
    readonly property bool charging:
        device.state === UPowerDeviceState.Charging

    // Select an icon based on battery level and charging state.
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

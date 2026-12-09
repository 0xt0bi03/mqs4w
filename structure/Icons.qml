pragma Singleton

import QtQuick
import Quickshell

// Central store for every Nerd Font glyph used by the shell.
// Structure and service components read their icons from here.

Singleton {
    id: root

    // Clock / calendar
    readonly property string clock: "󰥔"        // md-clock
    readonly property string calendar: "󰃭"     // md-calendar

    // Launcher
    readonly property string arch: "\uf303"    // nf-linux-archlinux

    // System status
    readonly property string wifi: "󰖩"         // md-wifi
    readonly property string disk: "󰋊"         // md-harddisk
    readonly property string memory: ""       // fa-memory
    readonly property string brightness: "󰃠"   // md-brightness_7

    // Battery
    readonly property string batteryCharging: "󰂄" // md-battery_charging
    readonly property string batteryOutline: "󰂎"  // md-battery_outline
    readonly property string battery10: "󰁺"       // md-battery_10
    readonly property string battery20: "󰁻"       // md-battery_20
    readonly property string battery30: "󰁼"       // md-battery_30
    readonly property string battery40: "󰁽"       // md-battery_40
    readonly property string battery50: "󰁾"       // md-battery_50
    readonly property string battery60: "󰁿"       // md-battery_60
    readonly property string battery70: "󰂀"       // md-battery_70
    readonly property string battery80: "󰂁"       // md-battery_80
    readonly property string battery90: "󰂂"       // md-battery_90
    readonly property string batteryFull: "󰁹"     // md-battery

    // Volume
    readonly property string volumeMuted: "󰖁"   // md-volume_off
    readonly property string volumeLow: "󰕿"     // md-volume_low
    readonly property string volumeMedium: "󰖀"  // md-volume_medium
    readonly property string volumeHigh: "󰕾"    // md-volume_high

    // Power
    readonly property string power: "󰐥"         // md-power
    readonly property string lock: "\uf033e"    // md-lock
    readonly property string reboot: "\uf0709"  // md-restart
}

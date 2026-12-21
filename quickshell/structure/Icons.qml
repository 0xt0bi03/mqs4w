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

    // Wallpaper picker
    readonly property string search: "\uf002"   // fa-search

    // Screenshot
    readonly property string screenshot: "󰄀"      // md-camera_image (pill)
    readonly property string screenshotFull: "\uf50c"      // nf-fa-camera
    readonly property string screenshotWindow: "\uf2d2"    // nf-fa-window_maximize-o

    // System status
    readonly property string wifi: "󰖩"         // md-wifi
    readonly property string wifiStrength1: "󰤟"  // md-wifi_strength_1
    readonly property string wifiStrength2: "󰤢"  // md-wifi_strength_2
    readonly property string wifiStrength3: "󰤥"  // md-wifi_strength_3
    readonly property string wifiStrength4: "󰤨"  // md-wifi_strength_4
    readonly property string wifiStrengthOff: "󰤭" // md-wifi_strength_off
    readonly property string refresh: "\uf021`"        // md-refresh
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
    readonly property string lock: "󰌾"    // md-lock
    readonly property string reboot: ""  // md-restart

    // Power profiles
    readonly property string batterySaver: "󰌪"  // power-saver profile
    readonly property string balanced: ""      // balanced profile
    readonly property string performance: ""   // performance profile
}

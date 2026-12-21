pragma Singleton

import QtQuick
import Quickshell

// Tracks which floating window is currently open. Because every floating
// window binds its visibility to `current`, opening one automatically closes
// the others.
Singleton {
    id: root

    // "", "launcher", "power", "battery", "wifi", "brightness", "speaker",
    // "screenshot" or "wall_switcher".
    property string current: ""

    // The main bar window. Focus grabs whitelist it so clicking a pill is
    // handled by that pill instead of being treated as an outside click.
    property var barWindow: null

    function open(name) {
        if (current === name)
            return

        current = name
    }

    function close(name) {
        if (current === name)
            current = ""
    }

    function closeAll() {
        current = ""
    }

    function toggle(name) {
        if (current === name)
            close(name)
        else
            open(name)
    }
}

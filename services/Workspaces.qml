pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../themes"

// Tracks Hyprland workspaces for the bar's workspace counter.
Singleton {
    id: root

    // Workspace ids shown in the counter, in display order.
    readonly property var ids: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

    // The tenth workspace is labelled "0" in the bar.
    function label(id) {
        return id === 10 ? "0" : String(id)
    }

    // Hyprland workspace object whose id matches, or null when it does not exist.
    function workspace(id) {
        const all = Hyprland.workspaces.values

        for (let i = 0; i < all.length; i++) {
            if (all[i].id === id)
                return all[i]
        }

        return null
    }

    function isActive(id) {
        const ws = workspace(id)
        return ws !== null && ws.active
    }

    function hasWindows(id) {
        const ws = workspace(id)
        return ws !== null && ws.toplevels.values.length > 0
    }

    // Colour of a counter entry, taken from themes/Gruvboxd.qml.
    function colorFor(id) {
        if (isActive(id))
            return Gruvboxd.greenBright

        if (hasWindows(id))
            return Gruvboxd.fg0

        return Gruvboxd.bg4
    }

    // Id of the focused workspace, or -1 when there is none.
    readonly property int activeId: {
        const ws = Hyprland.focusedWorkspace
        return ws === null ? -1 : ws.id
    }

    // Position of the focused workspace in `ids`, or -1 when it is not shown.
    readonly property int activeIndex: ids.indexOf(activeId)

    // Whether the moving border box should be visible.
    readonly property bool activeVisible: activeIndex >= 0

    // Switch to a workspace, even before it exists.
    function activate(id) {
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })")
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../structure"

Singleton {
    id: root

    // Power button icon.
    property string powerbutton: Icons.power

    // Actions. These only run when called, never on startup.
    function poweroff() { run(["systemctl", "poweroff"]) }
    function reboot()   { run(["systemctl", "reboot"]) }
    function suspend()  { run(["systemctl", "suspend"]) }

    function run(cmd) {
        if (runner.running)
            return

        runner.command = cmd
        runner.running = true
    }

    Process {
        id: runner
    }
}

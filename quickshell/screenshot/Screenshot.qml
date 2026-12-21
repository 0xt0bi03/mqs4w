pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../services"

// Screenshot tool: grim captures; the rectangle is drawn natively by
// ScDim.qml (slurp spawned from Quickshell never got seat input on this
// Hyprland version, so it is only used for the window picker).
//
//   screenshot pill click -> options window beside the pill
//   [fullscreen icon]     -> whole screen, saved immediately
//   [window icon]         -> pick a window, saved immediately
//   (no option clicked)   -> rectangular selection (ScDim); after the
//                            drag the shot waits for Enter before saving
//
// Rectangles use logical geometry throughout. grim expects physical
// pixels, so logical coordinates are multiplied by the output scale
// before capturing.
Singleton {
    id: root

    // -- State -------------------------------------------------------------

    // "", "options" or "selecting".
    property string mode: ""

    // Confirmed region (logical "x,y wxh"), non-empty while Enter is waited on.
    property string pendingGeometry: ""

    // Capture scale of the output being shot, filled in by the region probe.
    property real captureScale: 1.0

    readonly property bool busy: mode !== ""

    // -- Options geometry (bound from shell.qml to the pill + bar) ---------

    property int menuWidth: 80
    property int menuHeight: 33
    property int menuTopMargin: 35
    property int menuLeftMargin: 5

    // -- Capture helpers ---------------------------------------------------

    // Every screenshot (full screen, window and region) is saved here.
    // The folder is created by runCapture's `mkdir -p` when it is missing.
    readonly property string screenshotDir: {
        const home = Quickshell.env("HOME")
        return (home !== "" ? home : "/tmp") + "/Pictures/Screenshots"
    }

    function capturePath() {
        const stamp = new Date()
        const p2 = n => (n < 10 ? "0" : "") + n
        const name = "screenshot-"
            + stamp.getFullYear() + p2(stamp.getMonth() + 1) + p2(stamp.getDate())
            + "-" + p2(stamp.getHours()) + p2(stamp.getMinutes()) + p2(stamp.getSeconds())
            + ".png"
        return screenshotDir + "/" + name
    }

    // grim with the destination directory created first.
    function runCapture(args, label) {
        const path = args[args.length - 1]
        const dir = path.substring(0, path.lastIndexOf("/"))
        const quoted = args.map(arg => "'" + String(arg).replace(/'/g, "'\\''") + "'")
        captureProcess.command = ["sh", "-c",
            "mkdir -p '" + dir.replace(/'/g, "'\\''") + "' && grim " + quoted.join(" ")]
        captureProcess.label = label
        captureProcess.running = true
    }

    function cancelTool() {
        if (windowSelectProcess.running)
            windowSelectProcess.running = false
        mode = ""
        pendingGeometry = ""

        Popups.close("screenshot")
    }

    // -- Entry points ------------------------------------------------------

    function togglePill() {
        if (busy) {
            cancelTool()
        } else {
            pendingGeometry = ""
    
            mode = "options"
            Popups.open("screenshot")
        }
    }

    // Options window, first button: whole screen, no confirmation.
    function captureFullScreen() {
        mode = ""
        Popups.close("screenshot")
        runCapture([capturePath()], "full screen")
    }

    // Options window, second button: pick a window (slurp -r), no confirm.
    // hyprctl gives the window boxes in logical coordinates.
    function captureWindowPick() {
        mode = "selecting"
        Popups.close("screenshot")
        windowScaleProcess.running = true
    }

    // Pill click with no option chosen: free rectangle, Enter confirms.
    // ScDim draws the dim/box natively; only the capture scale is probed.
    function beginRegionSelection() {
        mode = "selecting"
        pendingGeometry = ""

        regionScaleProcess.running = true
    }

    // ScDim finished a drag: hold the box until Enter confirms it.
    function regionPicked(geometry) {
        pendingGeometry = geometry

    }

    // -- Confirmation ------------------------------------------------------

    function confirmSelection() {
        if (pendingGeometry === "")
            return

        const geometry = pendingGeometry
        pendingGeometry = ""
        mode = ""
        Popups.close("screenshot")

        const match = geometry.match(/^(-?\d+),(-?\d+) (\d+)x(\d+)$/)
        if (!match) {
            console.warn("Screenshot: bad geometry", geometry)
            return
        }

        const s = captureScale
        const x = Math.round(parseInt(match[1], 10) * s)
        const y = Math.round(parseInt(match[2], 10) * s)
        const w = Math.round(parseInt(match[3], 10) * s)
        const h = Math.round(parseInt(match[4], 10) * s)

        if (w <= 0 || h <= 0)
            return

        runCapture(["-g", x + "," + y + " " + w + "x" + h, capturePath()], "region")
    }

    // -- Processes ---------------------------------------------------------

    // Output scale for the region geometry (grim needs physical pixels).
    // ScDim itself needs no scale: it works in logical coordinates.
    Process {
        id: regionScaleProcess

        command: ["sh", "-c",
            "hyprctl monitors -j | python3 -c \"import json,sys; "
            + "print(json.load(sys.stdin)[0]['scale'])\""]

        stdout: SplitParser {
            onRead: data => {
                const scale = parseFloat(data.trim())

                if (!isNaN(scale) && scale > 0)
                    root.captureScale = scale
            }
        }
    }

    // Output scale for the window geometry (grim needs physical pixels).
    Process {
        id: windowScaleProcess

        command: ["sh", "-c",
            "hyprctl monitors -j | python3 -c \"import json,sys; "
            + "print(json.load(sys.stdin)[0]['scale'])\""]

        stdout: SplitParser {
            onRead: data => {
                const scale = parseFloat(data.trim())

                if (!isNaN(scale) && scale > 0) {
                    root.captureScale = scale
                    windowListProcess.running = true
                }
            }
        }
    }

    // Window boxes for the window picker (slurp -r needs predefined boxes).
    Process {
        id: windowListProcess

        command: ["sh", "-c",
            "hyprctl clients -j | python3 -c \"import json,sys; "
            + "[print('{},{ } {}x{}'.format(c['at'][0],c['at'][1],"
            + "c['size'][0],c['size'][1])) for c in json.load(sys.stdin)"
            + " if not c.get('hidden',False)]\""]

        stdout: StdioCollector {
            onStreamFinished: {
                const boxes = this.text.trim().split("\n")
                    .map(line => line.trim())
                    .filter(line => line !== "")

                if (boxes.length === 0) {
                    root.cancelTool()
                    return
                }

                windowSelectProcess.boxes = boxes
                windowSelectProcess.running = true
            }
        }
    }

    // Window selection. Output arrives on stdout once, so StdioCollector.
    // Shell-wrapped: slurp needs a normal shell-spawned seat context.
    Process {
        id: windowSelectProcess

        property var boxes: []

        command: {
            let quoted = ["slurp", "-r", "-f", "'%x,%y %wx%h'",
                          "-b", "'#00000066'", "-c", "'#fabd2faa'"]

            for (let i = 0; i < boxes.length; i++)
                quoted.push("-B", "'" + String(boxes[i]).replace(/'/g, "'\\''") + "'")

            return ["sh", "-c", "exec " + quoted.join(" ")]
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const geometry = this.text.trim()
                root.mode = ""

                if (geometry === "") {
                    root.cancelTool()
                    return
                }

                const match = geometry.match(/^(-?\d+),(-?\d+) (\d+)x(\d+)$/)

                if (!match)
                    return

                // Window boxes are logical; grim wants physical pixels.
                const s = root.captureScale
                const x = Math.round(parseInt(match[1], 10) * s)
                const y = Math.round(parseInt(match[2], 10) * s)
                const w = Math.round(parseInt(match[3], 10) * s)
                const h = Math.round(parseInt(match[4], 10) * s)

                if (w <= 0 || h <= 0)
                    return

                root.runCapture(["-g", x + "," + y + " " + w + "x" + h,
                                 root.capturePath()], "window")
            }
        }
    }

    // grim (destination directory is created by runCapture's shell -c).
    Process {
        id: captureProcess

        property string label: ""

        command: ["sh", "-c", "true"]

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Screenshot: grim failed for", label,
                             "(exit code " + exitCode + ")")
            label = ""
        }
    }

    IpcHandler {
        target: "screenshot"

        function toggle() { root.togglePill() }
        function fullScreen() { root.captureFullScreen() }
        function pickWindow() { root.captureWindowPick() }
        function region() { root.beginRegionSelection() }
    }
}

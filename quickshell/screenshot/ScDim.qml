import QtQuick
import Quickshell
import Quickshell.Wayland
import "../themes"

// Fullscreen selection layer for the screenshot tool.
//
// The rectangle is drawn natively here instead of by slurp: slurp spawned
// as a Quickshell Process child never receives seat input / never maps its
// layer surface on this Hyprland version (verified: no "selection" layer
// appeared, cursor stayed normal), while a terminal launch works. grim
// still does the capturing; slurp is only used for the window picker,
// where the user clicks a highlighted window (no drag) — and even that
// goes through a shell wrapper.
//
// States (driven by Screenshot.qml):
//   dragging      - mouse down, box follows the pointer
//   pending       - drag done, box held with a hole until Enter confirms
PanelWindow {
    id: root

    // True while Screenshot.qml wants the region tool active.
    property bool regionActive: false

    // Internal drag state: "idle", "dragging" or "pending" (Enter hold).
    property string phase: "idle"

    // Live drag rectangle (logical coordinates), driven by the drag below.
    property var liveBox: null

    // Confirmed rectangle waiting for Enter (set from Screenshot.qml).
    property var pendingBox: null

    // Emitted with the finished rectangle ("x,y wxh") when the mouse is
    // released after dragging far enough to count as a selection.
    signal regionPicked(string geometry)

    // Emitted when the user presses Escape.
    signal cancelled()

    // Parse "x,y wxh" (logical coordinates) into a box, or null.
    function parseGeometry(geometry) {
        const match = geometry.match(/^(-?\d+),(-?\d+) (\d+)x(\d+)$/)

        if (!match)
            return null

        return {
            x: parseInt(match[1], 10),
            y: parseInt(match[2], 10),
            w: parseInt(match[3], 10),
            h: parseInt(match[4], 10)
        }
    }

    color: "transparent"
    focusable: true
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "screenshot-dim"

    onVisibleChanged: {
        if (visible)
            Qt.callLater(function() { surface.forceActiveFocus() })
    }

    Item {
        id: surface

        anchors.fill: parent
        focus: true

        // Drag start point (logical). -1 height means "not started".
        property real startX: 0
        property real startY: 0
        property real boxX: 0
        property real boxY: 0
        property real boxW: 0
        property real boxH: 0

        Keys.onEscapePressed: root.cancelled()

        // The initial (pre-drag) state is a plain full-screen dim.
        Rectangle {
            anchors.fill: parent
            visible: root.phase === "idle"
            color: "#000000"
            opacity: 0.45
        }

        // Everything outside the current box is dimmed; the box itself is
        // left undimmed (the "hole").
        Item {
            id: dimGroup

            anchors.fill: parent
            visible: root.phase !== "idle"

            readonly property var box:
                root.phase === "pending" ? root.pendingBox : root.liveBox

            Rectangle {   // above
                x: 0
                y: 0
                width: parent.width
                height: parent.box ? parent.box.y : 0
                color: "#000000"
                opacity: 0.45
            }

            Rectangle {   // below
                x: 0
                y: parent.box ? parent.box.y + parent.box.h : parent.height
                width: parent.width
                height: parent.box ? parent.height - (parent.box.y + parent.box.h) : 0
                color: "#000000"
                opacity: 0.45
            }

            Rectangle {   // left
                x: 0
                y: parent.box ? parent.box.y : 0
                width: parent.box ? parent.box.x : 0
                height: parent.box ? parent.box.h : 0
                color: "#000000"
                opacity: 0.45
            }

            Rectangle {   // right
                x: parent.box ? parent.box.x + parent.box.w : parent.width
                y: parent.box ? parent.box.y : 0
                width: parent.box ? parent.width - (parent.box.x + parent.box.w) : 0
                height: parent.box ? parent.box.h : 0
                color: "#000000"
                opacity: 0.45
            }

            Rectangle {   // border
                x: parent.box ? parent.box.x : 0
                y: parent.box ? parent.box.y : 0
                width: parent.box ? parent.box.w : 0
                height: parent.box ? parent.box.h : 0

                color: "transparent"
                border.width: 2
                border.color: Gruvboxd.yellowBright
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.CrossCursor

            onPressed: mouse => {
                if (!root.regionActive || root.phase === "pending")
                    return

                surface.startX = mouse.x
                surface.startY = mouse.y
                surface.boxX = mouse.x
                surface.boxY = mouse.y
                surface.boxW = 0
                surface.boxH = 0
                root.phase = "dragging"
                root.liveBox = {
                    x: Math.round(surface.boxX),
                    y: Math.round(surface.boxY),
                    w: 0,
                    h: 0
                }
            }

            onPositionChanged: mouse => {
                if (!pressed)
                    return

                surface.boxX = Math.min(surface.startX, mouse.x)
                surface.boxY = Math.min(surface.startY, mouse.y)
                surface.boxW = Math.abs(mouse.x - surface.startX)
                surface.boxH = Math.abs(mouse.y - surface.startY)

                root.liveBox = {
                    x: Math.round(surface.boxX),
                    y: Math.round(surface.boxY),
                    w: Math.round(surface.boxW),
                    h: Math.round(surface.boxH)
                }
            }

            onReleased: mouse => {
                if (root.phase !== "dragging") {
                    return
                }

                surface.boxX = Math.min(surface.startX, mouse.x)
                surface.boxY = Math.min(surface.startY, mouse.y)
                surface.boxW = Math.abs(mouse.x - surface.startX)
                surface.boxH = Math.abs(mouse.y - surface.startY)

                const w = Math.round(surface.boxW)
                const h = Math.round(surface.boxH)

                if (w < 4 || h < 4) {   // click without drag: cancel
                    root.cancelled()
                    return
                }

                const geometry = Math.round(surface.boxX) + ","
                    + Math.round(surface.boxY) + " " + w + "x" + h
                root.phase = "pending"
                root.regionPicked(geometry)
            }

            onCanceled: root.cancelled()
        }
    }
}

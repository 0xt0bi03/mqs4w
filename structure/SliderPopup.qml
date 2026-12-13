import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../themes"

// Small vertical slider popup used by the brightness and volume pills.
// The handle sits at the top for the maximum value and at the bottom for the
// minimum value. Dragging anywhere on the panel moves the slider.
PanelWindow {
    id: root

    // Current value and the range it is mapped from.
    property real value: 0
    property real from: 0
    property real to: 100

    // Accent colour, matched to the owning pill.
    property color accentColor: Gruvboxd.fg0

    // Geometry, bound from shell.qml so the popup sits under its pill.
    property int menuTopMargin: 35
    property int menuLeftMargin: 5

    // Extra window whitelisted by the focus grab, normally the main bar.
    property var extraWindow: null

    // Emitted when the user clicks outside the popup or presses Escape.
    signal dismissed()

    // Emitted while the slider is moved. The owning service applies the value.
    signal moved(real value)

    // Width is bound to the owning pill's width so the popup lines up with it.
    property int panelWidth: 50
    readonly property int panelHeight: 150
    readonly property int frameBorder: 3

    readonly property int trackWidth: 10
    readonly property int trackHeight: 108
    readonly property int trackTop: 21

    readonly property int handleWidth: 28
    readonly property int handleHeight: 4
    readonly property real handleTravel: trackHeight - handleHeight

    // While dragging, show the value under the pointer instead of the value
    // coming back from the service, so the handle never lags behind.
    property bool dragging: false
    property real dragValue: value

    readonly property real effectiveValue: dragging ? dragValue : value

    readonly property real normalizedValue: {
        const span = to - from

        if (span <= 0)
            return 0

        return Math.max(0, Math.min(1, (effectiveValue - from) / span))
    }

    readonly property real handleY: trackTop + (1 - normalizedValue) * handleTravel

    focusable: true
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    implicitWidth: panelWidth
    implicitHeight: panelHeight

    anchors {
        top: true
        left: true
    }

    margins {
        top: root.menuTopMargin
        left: root.menuLeftMargin
    }

    // Close when the user clicks anywhere outside the popup or the bar.
    HyprlandFocusGrab {
        windows: root.extraWindow ? [root, root.extraWindow] : [root]
        active: root.visible
        onCleared: root.dismissed()
    }

    // Map a y position in the panel to a value. Clicking above the track
    // clamps to the maximum and below it clamps to the minimum.
    function valueFromY(y) {
        if (handleTravel <= 0)
            return to

        const center = y - trackTop - handleHeight / 2
        const ratio = 1 - center / handleTravel

        return from + Math.max(0, Math.min(1, ratio)) * (to - from)
    }

    function beginDrag(y) {
        dragging = true
        dragValue = valueFromY(y)
        root.moved(dragValue)
    }

    function updateDrag(y) {
        dragValue = valueFromY(y)
        root.moved(dragValue)
    }

    onVisibleChanged: {
        if (!visible) {
            dragging = false
            return
        }

        Qt.callLater(function() { frame.forceActiveFocus() })
    }

    Rectangle {
        id: frame

        anchors.fill: parent
        focus: true
        color: Gruvboxd.bg0_s
        border.width: root.frameBorder
        border.color: root.accentColor

        Rectangle {
            id: track

            x: (parent.width - width) / 2
            y: root.trackTop
            width: root.trackWidth
            height: root.trackHeight
            color: "transparent"
            border.width: 2
            border.color: root.accentColor
        }

        // Filled part below the handle, from the handle down to the minimum.
        Rectangle {
            x: track.x + 1
            width: track.width - 2
            y: root.handleY + root.handleHeight / 2
            height: Math.max(0, track.y + track.height - y)
            color: root.accentColor
            opacity: 0.35
        }

        Rectangle {
            id: handle

            x: (parent.width - width) / 2
            y: root.handleY
            width: root.handleWidth
            height: root.handleHeight
            color: root.accentColor
            radius: 1
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor

            onPressed: mouse => root.beginDrag(mouse.y)
            onPositionChanged: mouse => {
                if (pressed)
                    root.updateDrag(mouse.y)
            }
            onReleased: root.dragging = false
        }

        Shortcut {
            sequence: "Escape"
            onActivated: root.dismissed()
        }

        Shortcut {
            sequence: "Up"
            onActivated: root.moved(Math.min(root.to, root.value + 5))
        }

        Shortcut {
            sequence: "Down"
            onActivated: root.moved(Math.max(root.from, root.value - 5))
        }
    }
}

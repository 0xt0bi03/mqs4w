import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../services"
import "../themes"
import "."

// Horizontal sibling of the power menu's vertical options: two icon buttons
// in a row, shown right next to the screenshot pill while the tool is in
// "options" mode. Hidden while slurp runs (and while a selection waits for
// Enter) so it never ends up in the capture.
PanelWindow {
    id: root

    // Selection state lives in Screenshot.qml; this file only draws the
    // options window and forwards clicks to it.
    readonly property bool active: Screenshot.mode === "options"

    visible: root.active
    focusable: true
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    implicitWidth: Screenshot.menuWidth
    implicitHeight: Screenshot.menuHeight

    anchors {
        top: true
        left: true
    }

    margins {
        top: Screenshot.menuTopMargin
        left: Screenshot.menuLeftMargin
    }

    // Close when the user clicks anywhere outside the options or the bar.
    HyprlandFocusGrab {
        windows: Popups.barWindow ? [root, Popups.barWindow] : [root]
        active: root.visible
        onCleared: Screenshot.cancelTool()
    }

    onVisibleChanged: {
        if (!visible)
            return

        Qt.callLater(function() { frame.forceActiveFocus() })
    }

    Rectangle {
        id: frame

        anchors.fill: parent
        focus: true
        color: Gruvboxd.bg0_s
        border.width: 3
        border.color: Gruvboxd.yellowBright

        Shortcut {
            sequence: "Escape"
            onActivated: Screenshot.cancelTool()
        }

        Row {
            id: row

            anchors.fill: parent
            anchors.margins: 2
            spacing: 2

            // [󰄀] Capture the entire screen.
            Rectangle {
                width: (row.width - row.spacing) / 2
                height: row.height

                color: fullscreenMouse.containsMouse
                    ? Gruvboxd.yellowBright
                    : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "\uf50c"      // nf-fa-camera
                    color: fullscreenMouse.containsMouse
                        ? Gruvboxd.bg0_s
                        : Gruvboxd.fg0
                    font.family: "Iosevka Nerd Font"
                    font.pixelSize: 18
                    font.bold: true
                }

                MouseArea {
                    id: fullscreenMouse

                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true

                    onClicked: Screenshot.captureFullScreen()
                }
            }

            // [󰋒] Capture a particular open window.
            Rectangle {
                width: (row.width - row.spacing) / 2
                height: row.height

                color: windowMouse.containsMouse
                    ? Gruvboxd.yellowBright
                    : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "\uf2d2"      // nf-fa-window_maximize-o
                    color: windowMouse.containsMouse
                        ? Gruvboxd.bg0_s
                        : Gruvboxd.fg0
                    font.family: "Iosevka Nerd Font"
                    font.pixelSize: 18
                    font.bold: true
                }

                MouseArea {
                    id: windowMouse

                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true

                    onClicked: Screenshot.captureWindowPick()
                }
            }
        }
    }
}

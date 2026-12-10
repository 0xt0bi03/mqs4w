pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../structure"
import "../themes"

Singleton {
    id: root

    // Power button icon.
    property string powerbutton: Icons.power

    // Geometry of the dropdown. shell.qml binds these to the bar and power pill
    // so the menu always sits directly underneath the pill.
    property int menuWidth: 44
    property int menuTopMargin: 35
    property int menuRightMargin: 5

    // Index of the highlighted option: 0 = lock, 1 = poweroff, 2 = reboot.
    property int selectedIndex: 0

    readonly property var options: [
        { icon: Icons.lock },
        { icon: Icons.power },
        { icon: Icons.reboot }
    ]

    readonly property int optionHeight: 40
    readonly property int optionSpacing: 2
    readonly property int menuPadding: 4

    function openMenu() {
        Popups.open("power")
    }

    function closeMenu() {
        Popups.close("power")
    }

    function toggleMenu() {
        Popups.toggle("power")
    }

    function moveSelection(delta) {
        const count = options.length

        if (count === 0)
            return

        selectedIndex = (selectedIndex + delta + count) % count
    }

    function activateSelection() {
        if (selectedIndex === 1) {
            poweroff()
            closeMenu()
        } else if (selectedIndex === 2) {
            reboot()
            closeMenu()
        }

        // Lock is a placeholder for now and intentionally does nothing.
    }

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

    // Floating dropdown, right-aligned to the power pill and just below the bar.
    PanelWindow {
        id: menu

        visible: Popups.current === "power"
        focusable: true
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        implicitWidth: root.menuWidth
        implicitHeight: root.menuPadding * 2
            + root.optionHeight * root.options.length
            + root.optionSpacing * (root.options.length - 1)

        anchors {
            top: true
            right: true
        }

        margins {
            top: root.menuTopMargin
            right: root.menuRightMargin
        }

        // Close when the user clicks anywhere outside the menu or the bar.
        HyprlandFocusGrab {
            windows: Popups.barWindow ? [menu, Popups.barWindow] : [menu]
            active: menu.visible
            onCleared: root.closeMenu()
        }

        onVisibleChanged: {
            if (!visible)
                return

            root.selectedIndex = 0
            Qt.callLater(function() { frame.forceActiveFocus() })
        }

        Rectangle {
            id: frame

            anchors.fill: parent
            focus: true
            color: Gruvboxd.bg0_s
            border.width: 3
            border.color: Gruvboxd.blueBright

            Shortcut {
                sequence: "Up"
                onActivated: root.moveSelection(-1)
            }

            Shortcut {
                sequence: "Down"
                onActivated: root.moveSelection(1)
            }

            Shortcut {
                sequence: "Return"
                onActivated: root.activateSelection()
            }

            Shortcut {
                sequence: "Enter"
                onActivated: root.activateSelection()
            }

            Shortcut {
                sequence: "Escape"
                onActivated: root.closeMenu()
            }

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: root.menuPadding
                spacing: root.optionSpacing

                Repeater {
                    model: root.options

                    delegate: Rectangle {
                        required property var modelData
                        required property int index

                        width: column.width
                        height: root.optionHeight
                        color: root.selectedIndex === index
                            ? Gruvboxd.blueBright
                            : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.icon
                            color: root.selectedIndex === index
                                ? Gruvboxd.bg0_s
                                : Gruvboxd.fg0
                            font.family: "Iosevka Nerd Font"
                            font.pixelSize: 20
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true

                            onEntered: root.selectedIndex = index

                            onClicked: {
                                root.selectedIndex = index
                                root.activateSelection()
                            }
                        }
                    }
                }
            }
        }
    }

    // Allow SUPER + Esc to open/close the menu through Quickshell IPC.
    IpcHandler {
        target: "power"

        function toggle(): void { root.toggleMenu() }
        function open(): void { root.openMenu() }
        function close(): void { root.closeMenu() }
    }
}

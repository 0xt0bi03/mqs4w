pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../lockscreen"
import "../structure"
import "../themes"

Singleton {
    id: root

    // Power button icon.
    property string powerbutton: Icons.power

    // Geometry of the power dropdown. shell.qml binds these to the bar and
    // power pill so the menu always sits directly underneath the pill.
    property int menuWidth: 44
    property int menuTopMargin: 35
    property int menuLeftMargin: 5

    // Geometry of the battery profile dropdown. shell.qml binds these to the
    // bar and battery pill so it sits directly underneath that pill.
    property int profileMenuWidth: 44
    property int profileMenuTopMargin: 35
    property int profileMenuLeftMargin: 5

    // Index of the highlighted power option: 0 = lock, 1 = poweroff, 2 = reboot.
    property int selectedIndex: 0

    readonly property var options: [
        { icon: Icons.lock },
        { icon: Icons.power },
        { icon: Icons.reboot }
    ]

    // Battery profile currently active, as reported by power-profiles-daemon.
    property int profileIndex: 1

    // Battery profile highlighted in the dropdown.
    property int profileSelection: 1

    // Ordered to match the icons: 0 = saver, 1 = balanced, 2 = performance.
    readonly property var profiles: [
        { id: "power-saver", icon: Icons.batterySaver },
        { id: "balanced", icon: Icons.balanced },
        { id: "performance", icon: Icons.performance }
    ]

    // Latest profile requested while a powerprofilesctl write is still running.
    property string pendingProfile: ""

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

    function openProfileMenu() {
        profileSelection = profileIndex
        refreshProfile()
        Popups.open("battery")
    }

    function closeProfileMenu() {
        Popups.close("battery")
    }

    function toggleProfileMenu() {
        if (Popups.current === "battery")
            closeProfileMenu()
        else
            openProfileMenu()
    }

    function moveProfileSelection(delta) {
        const count = profiles.length

        if (count === 0)
            return

        profileSelection = (profileSelection + delta + count) % count
    }

    function activateProfileSelection() {
        applyProfile(profileSelection)
        closeProfileMenu()
    }

    function applyProfile(index) {
        const profile = profiles[index]

        if (!profile)
            return

        profileIndex = index

        if (profileWriter.running) {
            pendingProfile = profile.id
            return
        }

        writeProfile(profile.id)
    }

    function writeProfile(id) {
        profileWriter.command = ["powerprofilesctl", "set", id]
        profileWriter.running = true
    }

    function refreshProfile() {
        if (profileReader.running)
            return

        profileReader.running = true
    }

    function moveSelection(delta) {
        const count = options.length

        if (count === 0)
            return

        selectedIndex = (selectedIndex + delta + count) % count
    }

    function activateSelection() {
        if (selectedIndex === 0) {
            closeMenu()
            Lockscreen.lock()
        } else if (selectedIndex === 1) {
            poweroff()
            closeMenu()
        } else if (selectedIndex === 2) {
            reboot()
            closeMenu()
        }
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

    // Reads the active power profile. powerprofilesctl prints one of
    // power-saver, balanced or performance.
    Process {
        id: profileReader

        command: ["powerprofilesctl", "get"]

        stdout: SplitParser {
            onRead: data => {
                const id = data.trim()

                for (let i = 0; i < root.profiles.length; i++) {
                    if (root.profiles[i].id === id) {
                        root.profileIndex = i
                        root.profileSelection = i
                        return
                    }
                }
            }
        }
    }

    // Writes the selected power profile. Keeps only the newest request while
    // a write is already in flight.
    Process {
        id: profileWriter

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("Power: failed to set profile, exit code", exitCode)
                root.pendingProfile = ""
                return
            }

            if (root.pendingProfile !== "") {
                const next = root.pendingProfile
                root.pendingProfile = ""
                root.writeProfile(next)
                return
            }

            root.refreshProfile()
        }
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
            left: true
        }

        margins {
            top: root.menuTopMargin
            left: root.menuLeftMargin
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
            focusTimer.restart()
        }

        Timer {
            id: focusTimer
            interval: 30
            repeat: false
            onTriggered: if (menu.visible) frame.forceActiveFocus()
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
                enabled: menu.visible
                onActivated: root.moveSelection(-1)
            }

            Shortcut {
                sequence: "Down"
                enabled: menu.visible
                onActivated: root.moveSelection(1)
            }

            Shortcut {
                sequence: "Left"
                enabled: menu.visible
                onActivated: root.moveSelection(-1)
            }

            Shortcut {
                sequence: "Right"
                enabled: menu.visible
                onActivated: root.moveSelection(1)
            }

            Shortcut {
                sequence: "Return"
                enabled: menu.visible
                onActivated: root.activateSelection()
            }

            Shortcut {
                sequence: "Enter"
                enabled: menu.visible
                onActivated: root.activateSelection()
            }

            Shortcut {
                sequence: "Escape"
                enabled: menu.visible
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

    // Floating battery profile dropdown, right-aligned to the battery pill and
    // just below the bar. Icons are shown only; no text labels.
    PanelWindow {
        id: profileMenu

        visible: Popups.current === "battery"
        focusable: true
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        implicitWidth: root.profileMenuWidth
        implicitHeight: root.menuPadding * 2
            + root.optionHeight * root.profiles.length
            + root.optionSpacing * (root.profiles.length - 1)

        anchors {
            top: true
            left: true
        }

        margins {
            top: root.profileMenuTopMargin
            left: root.profileMenuLeftMargin
        }

        // Close when the user clicks anywhere outside the menu or the bar.
        HyprlandFocusGrab {
            windows: Popups.barWindow ? [profileMenu, Popups.barWindow] : [profileMenu]
            active: profileMenu.visible
            onCleared: root.closeProfileMenu()
        }

        onVisibleChanged: {
            if (!visible)
                return

            root.profileSelection = root.profileIndex
            root.refreshProfile()
            Qt.callLater(function() { profileFrame.forceActiveFocus() })
            profileFocusTimer.restart()
        }

        Timer {
            id: profileFocusTimer
            interval: 30
            repeat: false
            onTriggered: if (profileMenu.visible) profileFrame.forceActiveFocus()
        }

        Rectangle {
            id: profileFrame

            anchors.fill: parent
            focus: true
            color: Gruvboxd.bg0_s
            border.width: 3
            border.color: Gruvboxd.greenBright

            Shortcut {
                sequence: "Up"
                enabled: profileMenu.visible
                onActivated: root.moveProfileSelection(-1)
            }

            Shortcut {
                sequence: "Down"
                enabled: profileMenu.visible
                onActivated: root.moveProfileSelection(1)
            }

            Shortcut {
                sequence: "Left"
                enabled: profileMenu.visible
                onActivated: root.moveProfileSelection(-1)
            }

            Shortcut {
                sequence: "Right"
                enabled: profileMenu.visible
                onActivated: root.moveProfileSelection(1)
            }

            Shortcut {
                sequence: "Return"
                enabled: profileMenu.visible
                onActivated: root.activateProfileSelection()
            }

            Shortcut {
                sequence: "Enter"
                enabled: profileMenu.visible
                onActivated: root.activateProfileSelection()
            }

            Shortcut {
                sequence: "Escape"
                enabled: profileMenu.visible
                onActivated: root.closeProfileMenu()
            }

            Column {
                id: profileColumn

                anchors.fill: parent
                anchors.margins: root.menuPadding
                spacing: root.optionSpacing

                Repeater {
                    model: root.profiles

                    delegate: Rectangle {
                        required property var modelData
                        required property int index

                        width: profileColumn.width
                        height: root.optionHeight
                        color: root.profileSelection === index
                            ? Gruvboxd.greenBright
                            : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.icon
                            color: root.profileSelection === index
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

                            onEntered: root.profileSelection = index

                            onClicked: {
                                root.profileSelection = index
                                root.applyProfile(index)
                                root.closeProfileMenu()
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

        function toggle() { root.toggleMenu() }
        function open() { root.openMenu() }
        function close() { root.closeMenu() }
    }

    // Battery profile menu. Exposed over IPC for convenience; no keybind is
    // bound to it.
    IpcHandler {
        target: "battery_profile"

        function toggle() { root.toggleProfileMenu() }
        function open() { root.openProfileMenu() }
        function close() { root.closeProfileMenu() }
    }

    // Pick up the current profile on startup.
    Component.onCompleted: refreshProfile()
}

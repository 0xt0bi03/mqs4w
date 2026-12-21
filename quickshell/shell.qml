import QtQuick
import Quickshell
import "launcher"
import "lockscreen"
import "screenshot"
import "services"
import "structure"
import "themes"
import "wall_switcher"

// Clock, Datenday, Battery, Brightness, Speaker, Wifi, Workspaces and Power are
// singletons, so their state is read directly instead of instantiating them here.

Bar {
    id: topbar
    bg: "transparent"
    property string fontfam: "Iosevka Nerd Font"

    // Keep the wallpaper picker singleton instantiated so its IPC target and
    // keybind work even though it has no pill.
    readonly property var wallpaperSwitcher: Wall_switcher

    // Lockscreen overlay. Instantiated here so SUPER + L can reach its IPC
    // target even though it has no pill.
    readonly property var lockScreen: Lockscreen

    // Floating application launcher, hidden until toggled.
    Launcher {
        id: launcher
        fontfam: topbar.fontfam
        screen: topbar.screen
    }

    // Screenshot tool: dim layer + horizontal options window. Instantiated
    // here so their IPC/selection state exists before the pill is clicked.
    ScDim {
        id: scDim

        screen: topbar.screen
        // Selection overlay only: hidden while the options window is shown
        // (its exclusive keyboard focus would fight the options' focus grab).
        visible: Screenshot.mode === "selecting"
        regionActive: Screenshot.mode === "selecting"
        pendingBox: Screenshot.pendingGeometry !== ""
            ? scDim.parseGeometry(Screenshot.pendingGeometry) : null

        onRegionPicked: geometry => Screenshot.regionPicked(geometry)
        onCancelled: Screenshot.cancelTool()
    }

    ScOptions {
        id: scOptions

        screen: topbar.screen
    }

    // Battery notifications pushed through dunst (30% critical, 100% normal).
    // The component lives at the repo root in notifications/notification.qml.
    Loader {
        id: notifications

        active: true
        // Loaded via file:// because Quickshell blackholes URLs outside the
        // config root; notifications/ lives next to quickshell/ in the repo.
        source: "file://" + Quickshell.shellPath("../notifications/notification.qml")
    }

    // Enter confirms a pending region selection. Kept on the bar so it works
    // regardless of which popup currently holds keyboard focus.
    Shortcut {
        sequence: "Return"
        context: Qt.ApplicationShortcut

        onActivated: Screenshot.confirmSelection()
    }

    Shortcut {
        sequence: "Enter"
        context: Qt.ApplicationShortcut

        onActivated: Screenshot.confirmSelection()
    }

    // Clicking empty bar space counts as an outside click too. Pills sit above
    // this and handle their own clicks.
    MouseArea {
        anchors.fill: parent
        onClicked: Popups.closeAll()
    }

    // left row
    Rows {
        id: leftRow
        align: "left"

        // Launcher button.
        Pill {
            id: launcherPill
            icon: Icons.arch
            clickable: true

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.blueBright
            iconcolor: Gruvboxd.fg
            textcolor: Gruvboxd.fg

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: launcher.toggleLauncher()
            }
        }

        // Workspace counter: [1 2 3 4 5 6 7 8 9 0]
        Rectangle {
            id: workspaceCounter

            readonly property int cellWidth: 20
            readonly property int cellHeight: 24
            readonly property int cellSpacing: 0
            readonly property int paddingH: 8
            readonly property int paddingV: 4

            implicitWidth: workspaceRow.width + paddingH * 2
            implicitHeight: workspaceRow.height + paddingV * 2

            color: Gruvboxd.bg
            border.width: 3
            border.color: Gruvboxd.aqua

            // Border box that slides to whichever workspace is focused.
            // Declared before the numbers so it never sits over their clicks.
            Rectangle {
                x: workspaceRow.x
                    + Workspaces.activeIndex * (workspaceCounter.cellWidth + workspaceCounter.cellSpacing)
                y: workspaceRow.y
                width: workspaceCounter.cellWidth
                height: workspaceCounter.cellHeight

                visible: Workspaces.activeVisible
                color: "transparent"
                border.width: 2
                border.color: Gruvboxd.orangeBright

                Behavior on x {
                    NumberAnimation {
                        duration: 140
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Row {
                id: workspaceRow
                anchors.centerIn: parent
                spacing: workspaceCounter.cellSpacing

                Repeater {
                    model: Workspaces.ids

                    delegate: Item {
                        required property int modelData

                        width: workspaceCounter.cellWidth
                        height: workspaceCounter.cellHeight

                        Text {
                            anchors.centerIn: parent
                            text: Workspaces.label(modelData)
                            color: Workspaces.colorFor(modelData)

                            font.family: topbar.fontfam
                            font.pixelSize: 16
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Workspaces.activate(modelData)
                        }
                    }
                }
            }
        }

        // Screenshot button, immediately right of the workspace counter.
        // Clicking it dims the screen, shows the options window beside the
        // pill, and on entry starts the region selection.
        Pill {
            id: screenshotPill

            icon: Icons.screenshot
            clickable: true

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.yellowBright
            iconcolor: Gruvboxd.fg
            textcolor: Gruvboxd.fg

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Screenshot.togglePill()
            }
        }
    }

    // center row
    Rows {
        align: "center"

        Pill {
            // icon: Icons.clock
            label: Clock.time + " | " + Datenday.day + " | " + Datenday.date

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            basecolor: Gruvboxd.bg
            textcolor: Gruvboxd.fg0
            iconcolor: Gruvboxd.aquaBright
            bordercolor: Gruvboxd.aquaBright
        }
    }

    // right row
    Rows {
        id: rightRow
        align: "right"

        Pill {
            id: wifiPill
            icon: Wifi.icon
            label: Wifi.speed
            visible: Wifi.available
            clickable: true

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.purpleBright
            iconcolor: Gruvboxd.purpleBright
            textcolor: Gruvboxd.fg0

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Wifi.toggleMenu()
            }
        }



        // RAM usage.
        Pill {
            id: ram
            icon: Ram.icon
            label: Ram.used
            visible: Ram.available

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.redBright
            iconcolor: Gruvboxd.redBright
            textcolor: Gruvboxd.fg0
        }

        Pill {
            id: brightnessPill
            icon: Brightness.icon
            label: Brightness.percentage + "%"
            visible: Brightness.available
            clickable: true

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.orangeBright
            iconcolor: Gruvboxd.orangeBright
            textcolor: Gruvboxd.fg0

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Brightness.toggleMenu()
            }
        }

        Pill {
            id: speakerPill
            icon: Speaker.icon
            label: Speaker.percentage + "%"
            visible: Speaker.available
            clickable: true

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.yellowBright
            iconcolor: Gruvboxd.yellowBright
            textcolor: Gruvboxd.fg0

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Speaker.toggleMenu()
            }
        }
        Pill {
            id: batteryPill
            icon: Battery.icon
            label: Battery.percentage + "%"
            visible: Battery.available
            clickable: true

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.greenBright
            iconcolor: Gruvboxd.greenBright
            textcolor: Gruvboxd.fg0

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Power.toggleProfileMenu()
            }
        }


        Pill {
            id: powerPill
            icon: Power.powerbutton
            clickable: true

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.blueBright
            iconcolor: Gruvboxd.fg0
            textcolor: Gruvboxd.fg0

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Power.toggleMenu()
            }
        }
    }

    // Every popup sits directly below its pill. Left edges line up, and the
    // popups that belong to a pill stretch to that pill's width.
    Binding {
        target: Power
        property: "menuWidth"
        value: powerPill.width
    }

    Binding {
        target: Power
        property: "menuTopMargin"
        value: topbar.implicitHeight
    }

    Binding {
        target: Power
        property: "menuLeftMargin"
        value: rightRow.x + powerPill.x
    }

    // Keep the battery profile dropdown aligned with the battery pill.
    Binding {
        target: Power
        property: "profileMenuWidth"
        value: batteryPill.width
    }

    Binding {
        target: Power
        property: "profileMenuTopMargin"
        value: topbar.implicitHeight
    }

    Binding {
        target: Power
        property: "profileMenuLeftMargin"
        value: rightRow.x + batteryPill.x
    }

    // Wifi dropdown directly below its pill, anchored to the right corner.
    Binding {
        target: Wifi
        property: "menuLeftMargin"
        value: Math.max(0, Math.min(
            rightRow.x + wifiPill.x + wifiPill.width - 200,
            topbar.screen.width - 200))
    }

    Binding {
        target: Wifi
        property: "menuTopMargin"
        value: topbar.implicitHeight
    }

    // Brightness and speaker sliders sit under their pills and match width.
    Binding {
        target: Brightness
        property: "menuWidth"
        value: brightnessPill.width
    }

    Binding {
        target: Brightness
        property: "menuLeftMargin"
        value: rightRow.x + brightnessPill.x
    }

    Binding {
        target: Brightness
        property: "menuTopMargin"
        value: topbar.implicitHeight
    }

    Binding {
        target: Speaker
        property: "menuWidth"
        value: speakerPill.width
    }

    Binding {
        target: Speaker
        property: "menuLeftMargin"
        value: rightRow.x + speakerPill.x
    }

    Binding {
        target: Speaker
        property: "menuTopMargin"
        value: topbar.implicitHeight
    }

    // Screenshot options window: horizontally beside the screenshot pill,
    // vertically aligned with it within the bar (not below the bar).
    Binding {
        target: Screenshot
        property: "menuWidth"
        value: 80
    }

    Binding {
        target: Screenshot
        property: "menuHeight"
        value: screenshotPill.height
    }

    Binding {
        target: Screenshot
        property: "menuTopMargin"
        value: Math.round((topbar.implicitHeight - screenshotPill.height) / 2
            + screenshotPill.y)
    }

    Binding {
        target: Screenshot
        property: "menuLeftMargin"
        value: leftRow.x + screenshotPill.x + screenshotPill.width + 6
    }

    // Popups whitelist the bar window in their focus grab so clicking another
    // pill is seen by that pill instead of counting as an outside click.
    Component.onCompleted: Popups.barWindow = topbar
}


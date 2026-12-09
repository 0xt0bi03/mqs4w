import QtQuick
import Quickshell
import "launcher"
import "services"
import "structure"
import "themes"

// Clock, Datenday, Battery, Brightness, Speaker, Wifi, Workspaces and Power are
// singletons, so their state is read directly instead of instantiating them here.

Bar {
    id: topbar
    bg: "transparent"
    property string fontfam: "Iosevka Nerd Font"

    // Floating application launcher, hidden until toggled.
    Launcher {
        id: launcher
        fontfam: topbar.fontfam
        screen: topbar.screen
    }

    // left row
    Rows {
        align: "left"

        // Launcher button.
        Pill {
            id: launcherPill
            icon: Icons.arch

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            color: Gruvboxd.bg0_s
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
            border.color: Gruvboxd.greenBright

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

            // Border box that slides to whichever workspace is focused.
            Rectangle {
                x: workspaceRow.x
                    + Workspaces.activeIndex * (workspaceCounter.cellWidth + workspaceCounter.cellSpacing)
                y: workspaceRow.y
                width: workspaceCounter.cellWidth
                height: workspaceCounter.cellHeight

                visible: Workspaces.activeVisible
                color: "transparent"
                border.width: 2
                border.color: Gruvboxd.redBright

                Behavior on x {
                    NumberAnimation {
                        duration: 140
                        easing.type: Easing.OutCubic
                    }
                }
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

            color: Gruvboxd.bg
            textcolor: Gruvboxd.fg0
            iconcolor: Gruvboxd.aquaBright
            bordercolor: Gruvboxd.aquaBright
        }
    }

    // right row
    Rows {
        align: "right"

        Pill {
            icon: Wifi.icon
            label: Wifi.speed
            visible: Wifi.available

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.purpleBright
            iconcolor: Gruvboxd.purpleBright
            textcolor: Gruvboxd.fg0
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
            icon: Brightness.icon
            label: Brightness.percentage + "%"
            visible: Brightness.available

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.orangeBright
            iconcolor: Gruvboxd.orangeBright
            textcolor: Gruvboxd.fg0
        }

        Pill {
            icon: Battery.icon
            label: Battery.percentage + "%"
            visible: Battery.available

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.yellowBright
            iconcolor: Gruvboxd.yellowBright
            textcolor: Gruvboxd.fg0
        }

        Pill {
            icon: Speaker.icon
            label: Speaker.percentage + "%"
            visible: Speaker.available

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.greenBright
            iconcolor: Gruvboxd.greenBright
            textcolor: Gruvboxd.fg0
        }

        Pill {
            id: powerPill
            icon: Power.powerbutton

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

    // Keep the power dropdown aligned with the bar and its pill.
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
}


        // Placeholder disk reading until a disk service exists.
        // Pill {
        //     icon: Icons.disk
        //     label: ""

        //     fontfam: topbar.fontfam
        //     implicitHeight: topbar.implicitHeight - 2

        //     bordercolor: Gruvboxd.purpleBright
        //     iconcolor: Gruvboxd.purpleBright
        //     textcolor: Gruvboxd.fg0
        // }


        // Pill {
        //     icon: Icons.calendar

        //     fontfam: topbar.fontfam
        //     implicitHeight: topbar.implicitHeight - 2

        //     color: Gruvboxd.bg
        //     textcolor: Gruvboxd.fg0
        //     iconcolor: Gruvboxd.fg0
        //     bordercolor: Gruvboxd.fg0
        // }
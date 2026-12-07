import QtQuick
import Quickshell
import "services"

// topbar starts
Bar{
    id: topbar
    bg: "transparent"
    property string fontfam: "Iosevka Nerd Font Bold"
    

// instances for calling the functional parts
    Clock{
        id: clockinstance
    }
    Battery{
        id: batteryinstance
    }
    Speaker{
        id:speakerinstance
    }

// 3 separate columns of rows, left right and center
// center row
    Rows{
        align: "center"
        Pill{
            color: Gruvboxd.color03
            icon: "󰥔"
            label: clockinstance.time
            implicitHeight: topbar.implicitHeight - 2
        }
    }

// right row
    Rows{
        align: "right"

        Pill {
            icon: "󰖩"
            label: "wifiname"
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color27
            iconcolor: Gruvboxd.color27

        }
        Pill {
            icon: "󰖩"
            label: "wifiname"
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color15
            iconcolor: Gruvboxd.color15
        }
        Pill {
            icon: "󰖩"
            label: "wifiname"
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color17
            iconcolor: Gruvboxd.color17
        }
        Pill {
            id: batterypill
            icon: batteryinstance.icon
            label: batteryinstance.percentage+"%"
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color19
            iconcolor: Gruvboxd.color19
        }

        Pill {
            id: speakerpill
            icon: speakerinstance.icon
            label: speakerinstance.percentage + "%"
            visible: speakerinstance.available
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color21
            iconcolor: Gruvboxd.color21
        }
    }

}
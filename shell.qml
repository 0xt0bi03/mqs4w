import QtQuick
import Quickshell

Bar{
    id: topbar
    // bg: "transparent"


    Clock{
        id: clockinstance
    }
    Battery{
        id: batteryinstance
    }
    Speaker{
        id:speakerinstance
    }


    Rows{
        align: "center"
        Pill{
            color: Gruvboxd.color03
            icon: "󰥔"
            label: clockinstance.time
            implicitHeight: bar.implicitHeight - 5
        }
    }
    Rows{
        align: "right"

        Pill {
            icon: "󰖩"
            label: "wifiname"
            implicitHeight: bar.implicitHeight - 5
            border.color: Gruvboxd.color27
            iconcolor: Gruvboxd.color27
        }
        Pill {
            icon: "󰖩"
            label: "wifiname"
            implicitHeight: bar.implicitHeight - 5
            border.color: Gruvboxd.color15
            iconcolor: Gruvboxd.color15
        }
        Pill {
            icon: "󰖩"
            label: "wifiname"
            implicitHeight: bar.implicitHeight - 5
            border.color: Gruvboxd.color17
            iconcolor: Gruvboxd.color17
        }
        Pill {
            icon: batteryinstance.icon
            label: batteryinstance.percentage+"%"
            implicitHeight: bar.implicitHeight - 5
            border.color: Gruvboxd.color19
            iconcolor: Gruvboxd.color19
        }

        Pill {
            icon: speakerinstance.icon
            label: speakerinstance.percentage + "%"
            visible: speakerinstance.available
            implicitHeight: bar.implicitHeight - 5
            border.color: Gruvboxd.color21
            iconcolor: Gruvboxd.color21
        }
    }

}
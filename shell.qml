import QtQuick
import Quickshell
import "services"
import "structure"
import "themes"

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
    Brightness{
        id:brightnessinstance
    }
    Datenday{
        id: dateinstance
    }
    Power{
        id:powerinstance
    }

// 3 separate columns of rows, left right and center
// center row
    Rows{
        align: "center"
        Pill{
            icon: "󰥔"
            label: clockinstance.time

            implicitHeight: topbar.implicitHeight - 2

            color: Gruvboxd.color03
            textcolor: Gruvboxd.color13
            iconcolor: Gruvboxd.color13
            bordercolor: Gruvboxd.color13
        }

        Pill{
            icon: "󰃭 "
            label: dateinstance.date +" "+ dateinstance.day

            implicitHeight: topbar.implicitHeight - 2

            color: Gruvboxd.color03
            textcolor: Gruvboxd.color13
            iconcolor: Gruvboxd.color13
            bordercolor: Gruvboxd.color13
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
            textcolor: Gruvboxd.color13

        }
        Pill {
            icon: "󰖩"
            label: "wifiname"
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color15
            iconcolor: Gruvboxd.color15
            textcolor: Gruvboxd.color13
        }
        Pill {
            id: brightnesspill
            icon: brightnessinstance.icon
            label: brightnessinstance.percentage + "%"
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color23
            iconcolor: Gruvboxd.color23
            textcolor: Gruvboxd.color13
        }
        Pill {
            id: batterypill
            icon: batteryinstance.icon
            label: batteryinstance.percentage+"%"
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color19
            iconcolor: Gruvboxd.color19
            textcolor: Gruvboxd.color13
        }

        Pill {
            id: speakerpill
            icon: speakerinstance.icon
            label: speakerinstance.percentage + "%"
            visible: speakerinstance.available
            implicitHeight: topbar.implicitHeight - 2
            border.color: Gruvboxd.color21
            iconcolor: Gruvboxd.color21
            textcolor: Gruvboxd.color13
        }

        Pill {
            id: powerpill

            icon: powerinstance.powerbutton
            // powerinstance.powerbutton.fonti
            
            implicitHeight: topbar.implicitHeight - 2

            border.color: Gruvboxd.color21
            iconcolor: Gruvboxd.color21
            textcolor: Gruvboxd.color13
        }
    }

}
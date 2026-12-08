import QtQuick
import Quickshell
import "services"
import "structure"
import "themes"

// Clock, Datenday, Battery, Brightness, Speaker and Power are singletons,
// so their state is read directly instead of instantiating them here.

Bar {
    id: topbar
    bg: "transparent"
    property string fontfam: "Iosevka Nerd Font"

    // center row
    Rows {
        align: "center"

        Pill {
            icon: "󰥔"
            label: Clock.time

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            color: Gruvboxd.color03
            textcolor: Gruvboxd.color13
            iconcolor: Gruvboxd.color13
            bordercolor: Gruvboxd.color13
        }

        Pill {
            icon: "󰃭 "
            label: Datenday.date + " " + Datenday.day

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            color: Gruvboxd.color03
            textcolor: Gruvboxd.color13
            iconcolor: Gruvboxd.color13
            bordercolor: Gruvboxd.color13
        }
    }

    // right row
    Rows {
        align: "right"

        // Placeholder until a network service exists.
        Pill {
            icon: "󰖩"
            label: "wifiname"

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.color27
            iconcolor: Gruvboxd.color27
            textcolor: Gruvboxd.color13
        }

        Pill {
            icon: Brightness.icon
            label: Brightness.percentage + "%"
            visible: Brightness.available

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.color23
            iconcolor: Gruvboxd.color23
            textcolor: Gruvboxd.color13
        }

        Pill {
            icon: Battery.icon
            label: Battery.percentage + "%"
            visible: Battery.available

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.color19
            iconcolor: Gruvboxd.color19
            textcolor: Gruvboxd.color13
        }

        Pill {
            icon: Speaker.icon
            label: Speaker.percentage + "%"
            visible: Speaker.available

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.color21
            iconcolor: Gruvboxd.color21
            textcolor: Gruvboxd.color13
        }

        Pill {
            icon: Power.powerbutton

            fontfam: topbar.fontfam
            implicitHeight: topbar.implicitHeight - 2

            bordercolor: Gruvboxd.color21
            iconcolor: Gruvboxd.color21
            textcolor: Gruvboxd.color13
        }
    }
}

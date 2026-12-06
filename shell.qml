import QtQuick
import Quickshell

PanelWindow{
    id: bar
    anchors{
        top: true;
        left: true;
        right: true;
    }
    implicitHeight: 35
    // color: "transparent"
    color: "red"

    Clock{
        id: clockinstance
    }

    Pill {
        anchors.centerIn: parent
        icon: "󰥔"
        label: clockinstance.time
        implicitHeight: bar.implicitHeight - 5
    }

}
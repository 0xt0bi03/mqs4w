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
    Battery{
        id: batteryinstance
    }
    Speaker{
        id:speakerinstance
    }

    Row{
        id: pillcontainer

        anchors.centerIn: parent
        spacing: 6


        Pill {
            icon: "󰥔"
            label: clockinstance.time
            implicitHeight: bar.implicitHeight - 5
        }
        
    }

    Row{
        anchors{
            right: parent.right
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 6
        
        Pill {
            icon: "󰖩"
            label: "wifiname"
            implicitHeight: bar.implicitHeight - 5
        }
        Pill {
            icon: batteryinstance.icon
            label: batteryinstance.percentage+"%"
            implicitHeight: bar.implicitHeight - 5
        }
        // Pill {
        //     icon: speakerinstance.icon
        //     label: (speakerinstance.sink.audio.volume*100)+"%"
        //     implicitHeight: bar.implicitHeight - 5
            
        // }

        Pill {
            icon: speakerinstance.icon
            label: speakerinstance.percentage + "%"
            visible: speakerinstance.available
            implicitHeight: bar.implicitHeight - 5
        }
    }

}